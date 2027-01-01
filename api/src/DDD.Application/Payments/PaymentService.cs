using DDD.Localization;
using System.Security.Cryptography;
using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.AdminUsers;
using DDD.Auth;
using DDD.Common;
using DDD.Notifications;
using DDD.Permissions;
using DDD.Subscriptions;

namespace DDD.Payments;

/// <summary>
/// Bán gói trên web bằng chuyển khoản. Không có cổng thanh toán nào báo tiền về, nên gói chỉ mở
/// khi quản trị đối chiếu sao kê rồi xác nhận; khách bấm "đã chuyển" không tự mở được gì.
/// </summary>
public class PaymentService : IPaymentService
{
    private readonly IPaymentRepository _payments;
    private readonly ISubscriptionPlanRepository _plans;
    private readonly ISubscriptionRepository _subscriptions;
    private readonly ResourceGuard _guard;
    private readonly ICurrentUser _currentUser;
    private readonly INotificationService _notifications;
    private readonly IAdminRepository _admins;
    private readonly IEmailService _email;
    private readonly AuthOptions _authOptions;

    public PaymentService(
        IPaymentRepository payments,
        ISubscriptionPlanRepository plans,
        ISubscriptionRepository subscriptions,
        ResourceGuard guard,
        ICurrentUser currentUser,
        INotificationService notifications,
        IAdminRepository admins,
        IEmailService email,
        AuthOptions authOptions)
    {
        _payments = payments;
        _plans = plans;
        _subscriptions = subscriptions;
        _guard = guard;
        _currentUser = currentUser;
        _notifications = notifications;
        _admins = admins;
        _email = email;
        _authOptions = authOptions;
    }

    public async Task<TransferInfoDto> GetTransferInfoAsync(Guid customerId)
    {
        var account = await _payments.GetBankAccountAsync();
        var order = await _payments.GetLatestOrderAsync(customerId);

        return new TransferInfoDto
        {
            BankAccount = account is { IsEnabled: true } ? MapAccount(account) : null,
            LatestOrder = order == null ? null : MapOrder(order),
            QrContent = account is { IsEnabled: true, BankBin: { } bankBin } && order is { Status: TransferOrderStatus.Pending }
                ? VietQr.Content(bankBin, account.AccountNumber, order.Amount, order.Code)
                : null
        };
    }

    public async Task<TransferOrderDto> CreateOrderAsync(Guid customerId, CreateTransferOrderRequest request)
    {
        if (await _payments.GetBankAccountAsync() is not { IsEnabled: true })
            throw new InvalidOperationException(Lang.Pick(
                "Hiện chưa nhận thanh toán bằng chuyển khoản.",
                "Bank transfer payments aren't available right now."));

        var plan = await _plans.GetByIdAsync(request.SubscriptionPlanId);
        var amount = plan?.DiscountedPrice ?? plan?.Price ?? 0;
        // Gói liên kết ngân hàng chưa có tính năng nào để dùng, bán là thu tiền không.
        if (plan is not { IsActive: true, Category: SubscriptionPlanCategories.App } || amount <= 0)
            throw new InvalidOperationException(Lang.Pick("Gói này hiện không bán.", "This plan isn't for sale right now."));

        var latest = await _payments.GetLatestOrderAsync(customerId);
        if (latest?.Status == TransferOrderStatus.Reported)
            throw new InvalidOperationException(Lang.Pick(
                "Bạn đang có một đơn chờ xác nhận. Vui lòng đợi xử lý xong.",
                "You already have an order waiting for confirmation. Please wait until it's processed."));

        if (latest?.Status == TransferOrderStatus.Pending)
        {
            // Mở lại trang thì phải thấy đúng mã cũ: khách có thể đã chuyển theo mã đó.
            if (latest.SubscriptionPlanId == plan.Id && latest.Amount == amount) return MapOrder(latest);
            await _payments.TryMoveAsync(
                latest.Id, [TransferOrderStatus.Pending], TransferOrderStatus.Cancelled, DateTime.UtcNow);
        }

        var order = new TransferOrder
        {
            CustomerId = customerId,
            SubscriptionPlanId = plan.Id,
            Code = NewCode(),
            Amount = amount
        };
        await _payments.AddOrderAsync(order);

        order.SubscriptionPlan = plan;
        return MapOrder(order);
    }

    public async Task<TransferOrderDto> ReportTransferredAsync(Guid customerId, Guid orderId)
    {
        var order = await _payments.GetOrderAsync(orderId);
        if (order == null || order.CustomerId != customerId)
            throw new KeyNotFoundException(Lang.Pick("Không tìm thấy đơn.", "Order not found."));

        // Bấm hai lần hoặc quản trị vừa xác nhận xong thì giữ nguyên trạng thái đang có.
        if (await _payments.TryMoveAsync(
                orderId, [TransferOrderStatus.Pending], TransferOrderStatus.Reported, DateTime.UtcNow))
        {
            await _notifications.NotifyTransferReportedAsync();
            await EmailReviewersAsync(order);
        }

        return MapOrder((await _payments.GetOrderAsync(orderId))!);
    }

    public async Task<BankAccountDto> GetBankAccountAsync()
    {
        _guard.EnsureAdmin();
        return await _payments.GetBankAccountAsync() is { } account ? MapAccount(account) : new BankAccountDto();
    }

    public async Task<BankAccountDto> UpdateBankAccountAsync(UpdateBankAccountRequest request)
    {
        _guard.EnsureAdmin();

        var number = request.AccountNumber.Replace(" ", "");
        // Có ngân hàng cho dùng tên làm số tài khoản, nên nhận cả chữ.
        if (number.Length is < 4 or > 30 || !number.All(char.IsAsciiLetterOrDigit))
            throw new ArgumentException(Lang.Pick(
                "Số tài khoản phải từ 4 đến 30 chữ số hoặc chữ cái.",
                "Account number must be 4 to 30 letters or digits."));

        var bankBin = string.IsNullOrWhiteSpace(request.BankBin) ? null : request.BankBin.Trim();
        if (bankBin != null && (bankBin.Length != 6 || !bankBin.All(char.IsAsciiDigit)))
            throw new ArgumentException(Lang.Pick("Mã ngân hàng phải gồm đúng 6 chữ số.", "Bank code must be exactly 6 digits."));

        var account = new BankAccount
        {
            BankBin = bankBin,
            BankName = Require(request.BankName, Lang.Pick("tên ngân hàng", "the bank name")),
            AccountNumber = number,
            AccountName = Require(request.AccountName, Lang.Pick("tên chủ tài khoản", "the account holder name")),
            IsEnabled = request.IsEnabled,
            UpdatedAt = DateTime.UtcNow,
            UpdatedBy = _currentUser.UserId
        };
        await _payments.SaveBankAccountAsync(account);
        return MapAccount(account);
    }

    public async Task<PagedResult<TransferOrderDto>> GetOrdersAsync(int page, int pageSize, int? status, string? search)
    {
        _guard.EnsureAdmin();
        page = Math.Max(1, page);
        pageSize = Math.Clamp(pageSize, 1, 100);

        var (items, total) = await _payments.GetOrdersAsync(page, pageSize, (TransferOrderStatus?)status, search?.Trim());
        return new PagedResult<TransferOrderDto>(items.Select(MapOrderForAdmin).ToList(), page, pageSize, total);
    }

    public async Task<TransferOrderDto> ConfirmAsync(Guid orderId)
    {
        var order = await RequireOrderAsync(orderId);
        var plan = order.SubscriptionPlan!;
        var now = DateTime.UtcNow;

        // Mua thêm khi gói cũ còn hạn thì cộng nối tiếp, không để khách mất những ngày đã trả tiền.
        var current = await _subscriptions.GetActiveByCustomerIdAsync(order.CustomerId, plan.Category);
        var from = current is not null && current.EndDate > now ? current.EndDate : now;

        var opened = await _payments.TryConfirmAsync(orderId, new Subscription
        {
            CustomerId = order.CustomerId,
            SubscriptionPlanId = plan.Id,
            StartDate = now,
            EndDate = from.AddDays(plan.DurationDays),
            Amount = order.Amount,
            PaymentMethod = PaymentMethods.BankTransfer,
            PaymentId = order.Code,
            Status = "Active"
        }, now, _currentUser.UserId);

        if (!opened) throw new InvalidOperationException(Lang.Pick(
            "Đơn này đã được xác nhận trước đó.",
            "This order has already been confirmed."));

        if (order.Customer is { } customer)
        {
            var lastDay = DayZone.Of(customer.TimeZone).Today(from.AddDays(plan.DurationDays));
            // Người bấm là quản trị, người đọc thư là khách.
            using var language = Lang.Use(customer.Language);
            _ = _email.SendPlanActivatedEmailAsync(
                customer.Email, new PlanActivatedEmail(plan.Name, order.Amount, order.Code, lastDay));
        }

        return MapOrderForAdmin((await _payments.GetOrderAsync(orderId))!);
    }

    /// <summary>
    /// Trang quản trị chỉ báo khi đang mở, mà khách thì chờ gói, nên gửi thêm email. Không chờ gửi
    /// xong: máy chủ thư chậm thì khách phải đứng đợi một việc không liên quan tới họ.
    /// </summary>
    private async Task EmailReviewersAsync(TransferOrder order)
    {
        var reviewUrl = new Uri(new Uri(_authOptions.ResetPasswordUrl), "/payments").ToString();
        var email = new TransferReportedEmail(
            order.Customer?.FullName ?? string.Empty, order.Customer?.Email ?? string.Empty,
            order.SubscriptionPlan?.Name ?? string.Empty, order.Amount, order.Code, reviewUrl);

        // Người bấm là khách, người đọc thư là quản trị.
        using var language = Lang.Use(Lang.Vietnamese);
        foreach (var to in await _admins.GetEmailsWithPermissionAsync(PermissionDefinitions.Payments.Confirm))
            _ = _email.SendTransferReportedEmailAsync(to, email);
    }

    public async Task<TransferOrderDto> RejectAsync(Guid orderId)
    {
        await RequireOrderAsync(orderId);

        if (!await _payments.TryMoveAsync(
                orderId, [TransferOrderStatus.Pending, TransferOrderStatus.Reported],
                TransferOrderStatus.Rejected, DateTime.UtcNow, _currentUser.UserId))
            throw new InvalidOperationException(Lang.Pick(
                "Đơn này đã được xử lý trước đó.",
                "This order has already been processed."));
        return MapOrderForAdmin((await _payments.GetOrderAsync(orderId))!);
    }

    private async Task<TransferOrder> RequireOrderAsync(Guid id)
    {
        _guard.EnsureAdmin();
        return await _payments.GetOrderAsync(id) ?? throw new KeyNotFoundException(Lang.Pick(
            "Không tìm thấy đơn.",
            "Order not found."));
    }

    private static string Require(string value, string what)
    {
        var text = value.Trim();
        if (text.Length is 0 or > 100) throw new ArgumentException(Lang.Pick(
            $"Nhập {what}, tối đa 100 ký tự.",
            $"Enter {what}, up to 100 characters."));
        return text;
    }

    /// <summary>
    /// Bỏ các ký tự dễ đọc nhầm (0/O, 1/I/L) vì khách có thể gõ tay, và chỉ dùng chữ với số vì
    /// nhiều ngân hàng lược bỏ dấu trong nội dung chuyển khoản.
    /// </summary>
    private static string NewCode() =>
        "GOI" + RandomNumberGenerator.GetString("ABCDEFGHJKMNPQRSTUVWXYZ23456789", 8);

    private static BankAccountDto MapAccount(BankAccount account) => new()
    {
        BankName = account.BankName,
        BankBin = account.BankBin,
        AccountNumber = account.AccountNumber,
        AccountName = account.AccountName,
        IsEnabled = account.IsEnabled,
        UpdatedAt = account.UpdatedAt
    };

    private static TransferOrderDto MapOrder(TransferOrder order) => new()
    {
        Id = order.Id,
        SubscriptionPlanId = order.SubscriptionPlanId,
        PlanName = order.SubscriptionPlan?.Name ?? string.Empty,
        Code = order.Code,
        Amount = order.Amount,
        Status = (int)order.Status,
        CreatedAt = order.CreatedAt,
        ReportedAt = order.ReportedAt,
        ProcessedAt = order.ProcessedAt
    };

    private static TransferOrderDto MapOrderForAdmin(TransferOrder order)
    {
        var dto = MapOrder(order);
        dto.CustomerName = order.Customer?.FullName;
        dto.CustomerEmail = order.Customer?.Email;
        return dto;
    }
}

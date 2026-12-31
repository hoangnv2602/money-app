using DDD.Authorization;
using DDD.Common;
using DDD.HttpApi;
using DDD.Permissions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Payments;

[ApiController]
[Route("api/payments")]
[Authorize]
public class PaymentController : BaseApiController
{
    private readonly IPaymentService _payments;

    public PaymentController(IPaymentService payments)
    {
        _payments = payments;
    }

    /// <summary>Tài khoản nhận tiền và đơn gần nhất của người đang đăng nhập.</summary>
    [HttpGet("transfer")]
    public async Task<ActionResult<TransferInfoDto>> GetTransferInfo() =>
        Ok(await _payments.GetTransferInfoAsync(CurrentCustomerId));

    [HttpPost("transfer/orders")]
    public async Task<ActionResult<TransferOrderDto>> CreateOrder([FromBody] CreateTransferOrderRequest request) =>
        Ok(await _payments.CreateOrderAsync(CurrentCustomerId, request));

    /// <summary>Khách báo đã chuyển khoản. Không tự mở gói.</summary>
    [HttpPost("transfer/orders/{id:guid}/report")]
    public async Task<ActionResult<TransferOrderDto>> Report(Guid id) =>
        Ok(await _payments.ReportTransferredAsync(CurrentCustomerId, id));

    [HttpGet("bank-account")]
    [RequirePermission(PermissionDefinitions.Payments.View)]
    public async Task<ActionResult<BankAccountDto>> GetBankAccount() => Ok(await _payments.GetBankAccountAsync());

    [HttpPut("bank-account")]
    [RequirePermission(PermissionDefinitions.Payments.Configure)]
    public async Task<ActionResult<BankAccountDto>> UpdateBankAccount([FromBody] UpdateBankAccountRequest request) =>
        Ok(await _payments.UpdateBankAccountAsync(request));

    [HttpGet("orders")]
    [RequirePermission(PermissionDefinitions.Payments.View)]
    public async Task<ActionResult<PagedResult<TransferOrderDto>>> GetOrders(
        [FromQuery] int page = 1, [FromQuery] int pageSize = 10,
        [FromQuery] int? status = null, [FromQuery] string? search = null) =>
        Ok(await _payments.GetOrdersAsync(page, pageSize, status, search));

    [HttpPost("orders/{id:guid}/confirm")]
    [RequirePermission(PermissionDefinitions.Payments.Confirm)]
    public async Task<ActionResult<TransferOrderDto>> Confirm(Guid id) => Ok(await _payments.ConfirmAsync(id));

    [HttpPost("orders/{id:guid}/reject")]
    [RequirePermission(PermissionDefinitions.Payments.Confirm)]
    public async Task<ActionResult<TransferOrderDto>> Reject(Guid id) => Ok(await _payments.RejectAsync(id));
}

using DDD.Abstractions;
using DDD.Auth;
using DDD.Common;
using DDD.Exceptions;
using DDD.Localization;
using DDD.Subscriptions;

namespace DDD.Devices;

public class CustomerDeviceService : ICustomerDeviceService
{
    /// <summary>
    /// Số thiết bị của người chưa có gói nào đang hiệu lực. Hằng số trong code chứ không
    /// phải cột trên SubscriptionPlan: người dùng free không gắn với plan nào cả.
    /// </summary>
    public const int FreeTierMaxDevices = FreePlan.MaxDevices;

    private readonly ICustomerDeviceRepository _deviceRepository;
    private readonly ISubscriptionRepository _subscriptionRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly ResourceGuard _guard;
    private readonly ICurrentUser _currentUser;

    public CustomerDeviceService(
        ICustomerDeviceRepository deviceRepository,
        ISubscriptionRepository subscriptionRepository,
        IRefreshTokenRepository refreshTokenRepository,
        ResourceGuard guard,
        ICurrentUser currentUser)
    {
        _deviceRepository = deviceRepository;
        _subscriptionRepository = subscriptionRepository;
        _refreshTokenRepository = refreshTokenRepository;
        _guard = guard;
        _currentUser = currentUser;
    }

    public async Task<Guid> RegisterForLoginAsync(
        Guid customerId,
        DeviceRegistrationDto device,
        Guid? revokeDeviceId = null)
    {
        if (string.IsNullOrWhiteSpace(device.DeviceId))
            throw new ArgumentException(Lang.Pick("Thiếu thông tin thiết bị.", "Device information is missing."));

        // Nhường chỗ trước khi đếm: người dùng đã chọn thiết bị muốn đăng xuất ở lần gọi
        // trước, và mật khẩu vừa được kiểm ở AuthService nên yêu cầu này là chính chủ.
        if (revokeDeviceId is { } toRevoke)
            await RevokeForCustomerAsync(customerId, toRevoke);

        var existing = await _deviceRepository.GetByDeviceIdAsync(customerId, device.DeviceId);
        var now = DateTime.UtcNow;

        if (existing != null)
        {
            // Thiết bị cũ quay lại: không tính vào hạn mức nếu nó vẫn đang hoạt động, và
            // nếu từng bị thu hồi thì lúc này mới phải xin lại một chỗ.
            if (!existing.IsActive)
                await EnsureRoomForOneMoreAsync(customerId);

            existing.RevokedAt = null;
            existing.LastSeenAt = now;
            existing.DeviceName = device.DeviceName ?? existing.DeviceName;
            existing.Platform = device.Platform ?? existing.Platform;
            if (!string.IsNullOrWhiteSpace(device.FcmToken))
                existing.FcmToken = device.FcmToken;

            await _deviceRepository.UpdateAsync(existing);
            return existing.Id;
        }

        await EnsureRoomForOneMoreAsync(customerId);

        var created = await _deviceRepository.AddAsync(new CustomerDevice
        {
            CustomerId = customerId,
            DeviceId = device.DeviceId,
            DeviceName = device.DeviceName,
            Platform = device.Platform,
            FcmToken = device.FcmToken,
            CreatedAt = now,
            LastSeenAt = now
        });

        return created.Id;
    }

    public async Task TouchAsync(Guid deviceId)
    {
        var device = await _deviceRepository.GetByIdAsync(deviceId);
        if (device == null || !device.IsActive)
            return;

        device.LastSeenAt = DateTime.UtcNow;
        await _deviceRepository.UpdateAsync(device);
    }

    public async Task<List<CustomerDeviceDto>> GetMyDevicesAsync(string? currentDeviceId)
    {
        var customerId = _guard.RequireCustomerId();
        var devices = await _deviceRepository.GetActiveByCustomerIdAsync(customerId);

        return devices.Select(d => MapToDto(d, currentDeviceId)).ToList();
    }

    public async Task<int> GetMyDeviceLimitAsync()
        => await ResolveMaxDevicesAsync(_guard.RequireCustomerId());

    public async Task RevokeAsync(Guid id)
        => await RevokeForCustomerAsync(_guard.RequireCustomerId(), id);

    public async Task UpdateFcmTokenAsync(UpdateFcmTokenRequest request)
    {
        var customerId = _guard.RequireCustomerId();

        if (string.IsNullOrWhiteSpace(request.DeviceId))
            throw new ArgumentException(Lang.Pick("Thiếu thông tin thiết bị.", "Device information is missing."));

        var device = await _deviceRepository.GetByDeviceIdAsync(customerId, request.DeviceId);
        if (device is null || !device.IsActive)
            throw new KeyNotFoundException(Lang.Pick(
                "Thiết bị này chưa được đăng ký hoặc đã bị đăng xuất.",
                "This device isn't registered or has been logged out."));

        // Chuỗi rỗng nghĩa là "không nhận push nữa", khác với null của một request thiếu field.
        device.FcmToken = string.IsNullOrWhiteSpace(request.FcmToken) ? null : request.FcmToken;
        device.LastSeenAt = DateTime.UtcNow;
        await _deviceRepository.UpdateAsync(device);
    }

    /// <summary>
    /// Thu hồi thiết bị **và** mọi refresh token của nó. Thiếu bước thu hồi vé thì thiết bị
    /// vừa bị "đăng xuất" vẫn tự làm mới token và sống tiếp tới khi vé hết hạn.
    /// </summary>
    private async Task RevokeForCustomerAsync(Guid customerId, Guid deviceId)
    {
        var device = await _deviceRepository.GetByIdAsync(deviceId)
            ?? throw new KeyNotFoundException(Lang.Pick("Không tìm thấy thiết bị.", "Device not found."));

        // So tường minh chứ không dùng ResourceGuard.EnsureCustomer: hàm này còn được gọi
        // trong lúc đăng nhập, khi chưa có token nào để ICurrentUser đọc ra.
        if (device.CustomerId != customerId)
            throw new ForbiddenAccessException();

        if (device.IsActive)
        {
            device.RevokedAt = DateTime.UtcNow;
            await _deviceRepository.UpdateAsync(device);
        }

        var tokens = await _refreshTokenRepository.GetByCustomerIdAsync(customerId);
        foreach (var token in tokens.Where(t => t.CustomerDeviceId == deviceId && t.RevokedAt == null))
        {
            token.RevokedAt = DateTime.UtcNow;
            await _refreshTokenRepository.UpdateAsync(token);
        }
    }

    private async Task EnsureRoomForOneMoreAsync(Guid customerId)
    {
        var max = await ResolveMaxDevicesAsync(customerId);
        var active = await _deviceRepository.GetActiveByCustomerIdAsync(customerId);

        if (active.Count < max)
            return;

        throw new DeviceLimitReachedException(
            max,
            active.Select(d => MapToDto(d, currentDeviceId: null)).ToList());
    }

    private async Task<int> ResolveMaxDevicesAsync(Guid customerId)
    {
        var subscription = await _subscriptionRepository.GetActiveByCustomerIdAsync(
            customerId, SubscriptionPlanCategories.App);

        // Kiểm cả EndDate: repository chỉ lọc theo Status, và gói hết hạn chưa kịp đổi
        // Status sẽ âm thầm cho thêm thiết bị.
        var plan = subscription is not null && subscription.EndDate >= DateTime.UtcNow
            ? subscription.SubscriptionPlan
            : null;

        return plan?.MaxDevices ?? FreeTierMaxDevices;
    }

    private static CustomerDeviceDto MapToDto(CustomerDevice device, string? currentDeviceId) => new()
    {
        Id = device.Id,
        DeviceId = device.DeviceId,
        DeviceName = device.DeviceName,
        Platform = device.Platform,
        HasFcmToken = !string.IsNullOrWhiteSpace(device.FcmToken),
        CreatedAt = device.CreatedAt,
        LastSeenAt = device.LastSeenAt,
        DaysSinceLastSeen = (int)(DateTime.UtcNow.Date - device.LastSeenAt.Date).TotalDays,
        IsCurrentDevice = currentDeviceId != null && device.DeviceId == currentDeviceId
    };
}

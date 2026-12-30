namespace DDD.Devices;

public interface ICustomerDeviceService
{
    /// <summary>
    /// Ghi nhận thiết bị vừa đăng nhập và kiểm hạn mức theo gói.
    ///
    /// Nhận <paramref name="customerId"/> tường minh chứ không lấy từ <c>ICurrentUser</c>:
    /// lúc gọi thì access token còn chưa được cấp.
    /// </summary>
    /// <param name="revokeDeviceId">
    /// Thiết bị người dùng chọn đăng xuất để nhường chỗ. Chỉ thu hồi khi thiết bị đó thuộc
    /// chính khách hàng này — mật khẩu đã được kiểm ở bước trước.
    /// </param>
    /// <exception cref="ArgumentException">Thiếu thông tin thiết bị.</exception>
    /// <exception cref="DDD.Exceptions.DeviceLimitReachedException">Đã đủ số thiết bị của gói.</exception>
    Task<Guid> RegisterForLoginAsync(
        Guid customerId,
        DeviceRegistrationDto device,
        Guid? revokeDeviceId = null);

    /// <summary>Đóng dấu thiết bị còn hoạt động; gọi mỗi lần làm mới token.</summary>
    Task TouchAsync(Guid deviceId);

    /// <summary>
    /// Thiết bị đang hoạt động của chính người gọi.
    /// </summary>
    /// <param name="currentDeviceId">
    /// Id thiết bị của client đang gọi, để đánh dấu <c>isCurrentDevice</c>. Server không tự
    /// suy ra được: access token không mang id thiết bị.
    /// </param>
    Task<List<CustomerDeviceDto>> GetMyDevicesAsync(string? currentDeviceId);

    /// <summary>Số thiết bị tối đa của người gọi theo gói đang hiệu lực.</summary>
    Task<int> GetMyDeviceLimitAsync();

    /// <summary>
    /// Đăng xuất một thiết bị từ xa: thu hồi thiết bị và mọi refresh token của nó.
    /// </summary>
    /// <exception cref="KeyNotFoundException">Không có thiết bị nào với id này.</exception>
    Task RevokeAsync(Guid id);

    /// <exception cref="KeyNotFoundException">Thiết bị chưa được đăng ký hoặc đã bị thu hồi.</exception>
    Task UpdateFcmTokenAsync(UpdateFcmTokenRequest request);
}

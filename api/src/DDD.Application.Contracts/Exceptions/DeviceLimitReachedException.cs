using DDD.Devices;
using DDD.Localization;

namespace DDD.Exceptions;

/// <summary>
/// Đăng nhập bị chặn vì đã đủ số thiết bị của gói. Middleware đổi thành 403 với mã
/// <c>DEVICE_LIMIT_REACHED</c> và **kèm danh sách thiết bị** vào response.
///
/// Danh sách phải đi cùng lỗi chứ không để client tự gọi <c>GET /api/devices</c>: lúc này
/// người dùng chưa có access token nào để gọi endpoint đó.
/// </summary>
public class DeviceLimitReachedException : Exception
{
    public int MaxDevices { get; }

    public IReadOnlyList<CustomerDeviceDto> Devices { get; }

    public DeviceLimitReachedException(int maxDevices, IReadOnlyList<CustomerDeviceDto> devices)
        : base(Lang.Pick(
            $"Gói của bạn cho phép {maxDevices} thiết bị. Hãy đăng xuất một thiết bị rồi thử lại.",
            $"Your plan allows {maxDevices} devices. Log out of one device and try again."))
    {
        MaxDevices = maxDevices;
        Devices = devices;
    }
}

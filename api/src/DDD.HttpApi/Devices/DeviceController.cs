using DDD.Devices;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.HttpApi.Devices;

/// <summary>
/// Thiết bị đã đăng nhập của chính người gọi. Không có endpoint nào nhận customerId:
/// danh tính lấy từ token.
/// </summary>
[ApiController]
[Route("api/devices")]
[Authorize]
public class DeviceController : ControllerBase
{
    private readonly ICustomerDeviceService _deviceService;

    public DeviceController(ICustomerDeviceService deviceService)
    {
        _deviceService = deviceService;
    }

    /// <param name="deviceId">
    /// Id thiết bị của app đang gọi, để đánh dấu dòng nào là "thiết bị này". Bỏ trống thì
    /// mọi dòng đều có <c>isCurrentDevice: false</c>.
    /// </param>
    [HttpGet]
    public async Task<ActionResult<DeviceListDto>> GetMine([FromQuery] string? deviceId)
        => Ok(new DeviceListDto
        {
            Devices = await _deviceService.GetMyDevicesAsync(deviceId),
            MaxDevices = await _deviceService.GetMyDeviceLimitAsync()
        });

    /// <summary>Đăng xuất một thiết bị từ xa. Thu hồi luôn refresh token của nó.</summary>
    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Revoke(Guid id)
    {
        await _deviceService.RevokeAsync(id);
        return NoContent();
    }

    /// <summary>
    /// Cập nhật token nhận push. Endpoint riêng vì token Firebase xoay vòng ngoài luồng
    /// đăng nhập — chờ tới lần đăng nhập sau là mất thông báo suốt thời gian đó.
    /// </summary>
    [HttpPut("fcm-token")]
    public async Task<IActionResult> UpdateFcmToken([FromBody] UpdateFcmTokenRequest request)
    {
        await _deviceService.UpdateFcmTokenAsync(request);
        return NoContent();
    }
}

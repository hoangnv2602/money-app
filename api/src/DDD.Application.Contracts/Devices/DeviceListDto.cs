namespace DDD.Devices;

public class DeviceListDto
{
    public List<CustomerDeviceDto> Devices { get; set; } = [];

    /// <summary>Số thiết bị tối đa theo gói đang hiệu lực, để app hiện "2/3 thiết bị".</summary>
    public int MaxDevices { get; set; }
}

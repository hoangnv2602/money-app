using DDD.Abstractions;
using DDD.Auth;
using DDD.Common;
using DDD.Devices;
using DDD.Exceptions;
using DDD.Subscriptions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Devices;

/// <summary>
/// Hạn mức thiết bị là chỗ dễ sai âm thầm: đếm nhầm một dòng là người dùng bị chặn đăng
/// nhập trên chính cái điện thoại của mình, hoặc ngược lại là hạn mức không có tác dụng.
/// </summary>
public class CustomerDeviceServiceTests
{
    private readonly ICustomerDeviceRepository _devices = Substitute.For<ICustomerDeviceRepository>();
    private readonly ISubscriptionRepository _subscriptions = Substitute.For<ISubscriptionRepository>();
    private readonly IRefreshTokenRepository _refreshTokens = Substitute.For<IRefreshTokenRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();

    private readonly Guid _customerId = Guid.NewGuid();

    private CustomerDeviceService CreateService() => new(
        _devices, _subscriptions, _refreshTokens,
        new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()), _currentUser);

    private static DeviceRegistrationDto Registration(string deviceId = "device-1") => new()
    {
        DeviceId = deviceId,
        DeviceName = "Android 13",
        Platform = "android"
    };

    private CustomerDevice ActiveDevice(string deviceId, DateTime? lastSeen = null) => new()
    {
        Id = Guid.NewGuid(),
        CustomerId = _customerId,
        DeviceId = deviceId,
        LastSeenAt = lastSeen ?? DateTime.UtcNow
    };

    private void ArrangeActiveDevices(params CustomerDevice[] devices)
        => _devices.GetActiveByCustomerIdAsync(_customerId).Returns(devices.ToList());

    private void ArrangePlan(int maxDevices, int endsInDays = 30)
        => _subscriptions.GetActiveByCustomerIdAsync(_customerId, Arg.Any<string>()).Returns(new Subscription
        {
            CustomerId = _customerId,
            EndDate = DateTime.UtcNow.AddDays(endsInDays),
            SubscriptionPlan = new SubscriptionPlan { MaxDevices = maxDevices }
        });

    [Fact]
    public async Task Thiet_bi_dau_tien_cua_nguoi_dung_free_duoc_dang_nhap()
    {
        ArrangeActiveDevices();
        _devices.AddAsync(Arg.Any<CustomerDevice>()).Returns(c => c.Arg<CustomerDevice>());

        await CreateService().RegisterForLoginAsync(_customerId, Registration());

        await _devices.Received(1).AddAsync(Arg.Is<CustomerDevice>(d => d.DeviceId == "device-1"));
    }

    /// <summary>Không có gói nào thì hạn mức là 2: một điện thoại và một trình duyệt.</summary>
    [Fact]
    public async Task Nguoi_dung_free_bi_chan_o_thiet_bi_thu_ba()
    {
        ArrangeActiveDevices(ActiveDevice("device-cu"), ActiveDevice("trinh-duyet"));

        var ex = await Assert.ThrowsAsync<DeviceLimitReachedException>(
            () => CreateService().RegisterForLoginAsync(_customerId, Registration("device-moi")));

        Assert.Equal(CustomerDeviceService.FreeTierMaxDevices, ex.MaxDevices);
        Assert.Equal(2, ex.Devices.Count);
        Assert.Equal("device-cu", ex.Devices[0].DeviceId);
    }

    [Fact]
    public async Task Goi_cho_ba_thiet_bi_thi_thiet_bi_thu_ba_van_vao_duoc()
    {
        ArrangePlan(maxDevices: 3);
        ArrangeActiveDevices(ActiveDevice("d1"), ActiveDevice("d2"));
        _devices.AddAsync(Arg.Any<CustomerDevice>()).Returns(c => c.Arg<CustomerDevice>());

        await CreateService().RegisterForLoginAsync(_customerId, Registration("d3"));

        await _devices.Received(1).AddAsync(Arg.Any<CustomerDevice>());
    }

    [Fact]
    public async Task Goi_cho_ba_thiet_bi_thi_thiet_bi_thu_tu_bi_chan()
    {
        ArrangePlan(maxDevices: 3);
        ArrangeActiveDevices(ActiveDevice("d1"), ActiveDevice("d2"), ActiveDevice("d3"));

        var ex = await Assert.ThrowsAsync<DeviceLimitReachedException>(
            () => CreateService().RegisterForLoginAsync(_customerId, Registration("d4")));

        Assert.Equal(3, ex.MaxDevices);
        Assert.Equal(3, ex.Devices.Count);
    }

    /// <summary>
    /// Repository chỉ lọc theo Status == "Active"; gói đã qua EndDate mà chưa kịp đổi
    /// Status không được phép cho thêm thiết bị.
    /// </summary>
    [Fact]
    public async Task Goi_da_qua_ngay_ket_thuc_thi_tinh_nhu_free()
    {
        ArrangePlan(maxDevices: 5, endsInDays: -1);
        ArrangeActiveDevices(ActiveDevice("d1"), ActiveDevice("d2"));

        var ex = await Assert.ThrowsAsync<DeviceLimitReachedException>(
            () => CreateService().RegisterForLoginAsync(_customerId, Registration("d3")));

        Assert.Equal(CustomerDeviceService.FreeTierMaxDevices, ex.MaxDevices);
    }

    /// <summary>
    /// Đăng nhập lại trên đúng thiết bị đang hoạt động thì không xin thêm chỗ, và không
    /// tạo dòng thứ hai — nếu không thì mở app lại vài lần là hết hạn mức.
    /// </summary>
    [Fact]
    public async Task Dang_nhap_lai_tren_thiet_bi_cu_khong_chiem_them_cho()
    {
        var existing = ActiveDevice("device-1");
        _devices.GetByDeviceIdAsync(_customerId, "device-1").Returns(existing);
        ArrangeActiveDevices(existing);   // đã đầy hạn mức free

        var id = await CreateService().RegisterForLoginAsync(_customerId, Registration());

        Assert.Equal(existing.Id, id);
        await _devices.DidNotReceive().AddAsync(Arg.Any<CustomerDevice>());
        await _devices.Received(1).UpdateAsync(existing);
    }

    /// <summary>Thiết bị đã đăng xuất quay lại thì phải xin chỗ như thiết bị mới.</summary>
    [Fact]
    public async Task Thiet_bi_da_thu_hoi_quay_lai_van_bi_kiem_han_muc()
    {
        var revoked = ActiveDevice("device-1");
        revoked.RevokedAt = DateTime.UtcNow.AddDays(-1);
        _devices.GetByDeviceIdAsync(_customerId, "device-1").Returns(revoked);
        ArrangeActiveDevices(ActiveDevice("device-khac"), ActiveDevice("them-mot-may"));

        await Assert.ThrowsAsync<DeviceLimitReachedException>(
            () => CreateService().RegisterForLoginAsync(_customerId, Registration()));
    }

    [Fact]
    public async Task Thiet_bi_da_thu_hoi_duoc_dung_lai_dung_dong_cu_khi_con_cho()
    {
        var revoked = ActiveDevice("device-1");
        revoked.RevokedAt = DateTime.UtcNow.AddDays(-1);
        _devices.GetByDeviceIdAsync(_customerId, "device-1").Returns(revoked);
        ArrangeActiveDevices();

        var id = await CreateService().RegisterForLoginAsync(_customerId, Registration());

        Assert.Equal(revoked.Id, id);
        Assert.Null(revoked.RevokedAt);
        await _devices.DidNotReceive().AddAsync(Arg.Any<CustomerDevice>());
    }

    /// <summary>
    /// Người dùng chọn đăng xuất một thiết bị để nhường chỗ: phải thu hồi trước khi đếm,
    /// không thì lần đăng nhập này vẫn bị chặn dù đã chọn.
    /// </summary>
    [Fact]
    public async Task Chon_thu_hoi_mot_thiet_bi_thi_dang_nhap_duoc_ngay_lan_do()
    {
        var old = ActiveDevice("device-cu");
        _devices.GetByIdAsync(old.Id).Returns(old);
        _refreshTokens.GetByCustomerIdAsync(_customerId).Returns(new List<RefreshToken>());
        _devices.AddAsync(Arg.Any<CustomerDevice>()).Returns(c => c.Arg<CustomerDevice>());

        // Danh sách tính từ trạng thái thật của thiết bị cũ: nếu việc thu hồi xảy ra *sau*
        // bước đếm thì lúc đếm nó vẫn còn hoạt động và lần đăng nhập này phải bị chặn.
        _devices.GetActiveByCustomerIdAsync(_customerId).Returns(_ =>
            old.IsActive ? new List<CustomerDevice> { old } : new List<CustomerDevice>());

        await CreateService().RegisterForLoginAsync(_customerId, Registration("device-moi"), old.Id);

        Assert.NotNull(old.RevokedAt);
        await _devices.Received(1).AddAsync(Arg.Any<CustomerDevice>());
    }

    /// <summary>
    /// Thu hồi thiết bị phải thu hồi luôn refresh token của nó — thiếu bước này thì thiết
    /// bị vừa bị đăng xuất vẫn tự làm mới token và sống tiếp.
    /// </summary>
    [Fact]
    public async Task Thu_hoi_thiet_bi_thu_hoi_luon_refresh_token_cua_no()
    {
        var device = ActiveDevice("device-1");
        var tokenCuaThietBi = new RefreshToken { CustomerId = _customerId, CustomerDeviceId = device.Id };
        var tokenThietBiKhac = new RefreshToken { CustomerId = _customerId, CustomerDeviceId = Guid.NewGuid() };

        _currentUser.CustomerId.Returns(_customerId);
        _devices.GetByIdAsync(device.Id).Returns(device);
        _refreshTokens.GetByCustomerIdAsync(_customerId)
            .Returns(new List<RefreshToken> { tokenCuaThietBi, tokenThietBiKhac });

        await CreateService().RevokeAsync(device.Id);

        Assert.NotNull(device.RevokedAt);
        Assert.NotNull(tokenCuaThietBi.RevokedAt);
        Assert.Null(tokenThietBiKhac.RevokedAt);
    }

    [Fact]
    public async Task Khong_thu_hoi_duoc_thiet_bi_cua_nguoi_khac()
    {
        var deviceCuaNguoiKhac = new CustomerDevice
        {
            Id = Guid.NewGuid(),
            CustomerId = Guid.NewGuid(),
            DeviceId = "device-la"
        };
        _currentUser.CustomerId.Returns(_customerId);
        _devices.GetByIdAsync(deviceCuaNguoiKhac.Id).Returns(deviceCuaNguoiKhac);

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().RevokeAsync(deviceCuaNguoiKhac.Id));

        Assert.Null(deviceCuaNguoiKhac.RevokedAt);
    }

    [Fact]
    public async Task Thieu_deviceId_thi_tu_choi_dang_nhap()
    {
        await Assert.ThrowsAsync<ArgumentException>(
            () => CreateService().RegisterForLoginAsync(_customerId, new DeviceRegistrationDto()));
    }

    [Fact]
    public async Task Cap_nhat_fcm_token_cho_thiet_bi_cua_chinh_minh()
    {
        var device = ActiveDevice("device-1");
        _currentUser.CustomerId.Returns(_customerId);
        _devices.GetByDeviceIdAsync(_customerId, "device-1").Returns(device);

        await CreateService().UpdateFcmTokenAsync(new UpdateFcmTokenRequest
        {
            DeviceId = "device-1",
            FcmToken = "fcm-abc"
        });

        Assert.Equal("fcm-abc", device.FcmToken);
    }

    /// <summary>Chuỗi rỗng nghĩa là "không nhận push nữa", phải xoá token đang lưu.</summary>
    [Fact]
    public async Task Fcm_token_rong_thi_xoa_token_dang_luu()
    {
        var device = ActiveDevice("device-1");
        device.FcmToken = "fcm-cu";
        _currentUser.CustomerId.Returns(_customerId);
        _devices.GetByDeviceIdAsync(_customerId, "device-1").Returns(device);

        await CreateService().UpdateFcmTokenAsync(new UpdateFcmTokenRequest
        {
            DeviceId = "device-1",
            FcmToken = ""
        });

        Assert.Null(device.FcmToken);
    }
}

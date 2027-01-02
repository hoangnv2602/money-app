using Microsoft.Extensions.DependencyInjection;
using System.Net;
using DDD.Abstractions.Infrastructure;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Infrastructure.Services;
using DDD.Payments;
using DDD.Subscriptions;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;
using NSubstitute.ExceptionExtensions;

namespace DDD.Application.Tests.Subscriptions;

public class StorePurchaseServiceTests
{
    private const string Token = "ma-mua-hang";

    private readonly IStorePurchaseRepository _purchases = Substitute.For<IStorePurchaseRepository>();
    private readonly ISubscriptionPlanRepository _plans = Substitute.For<ISubscriptionPlanRepository>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IGooglePlayClient _google = Substitute.For<IGooglePlayClient>();
    private readonly GooglePlayOptions _options = new() { ServiceAccountJson = "{}" };
    private readonly Guid _customerId = Guid.NewGuid();
    private readonly DateTime _expiry = DateTime.UtcNow.AddDays(30);
    private readonly SubscriptionPlan _plan = new()
    {
        Name = "Premium tháng", Price = 49_000m, GooglePlayProductId = "premium_monthly"
    };

    private StorePurchase? _saved;

    public StorePurchaseServiceTests()
    {
        _plans.GetByGooglePlayProductIdAsync("premium_monthly").Returns(_plan);
        _purchases.SaveAsync(Arg.Do<StorePurchase>(p => _saved = p)).Returns(Task.CompletedTask);
    }

    private StorePurchaseService Service() => new(
        _purchases, _plans, _customers, _google, _options, NullLogger<StorePurchaseService>.Instance);

    private GooglePlayPurchase Google(string state = GooglePlayStates.Active) => new()
    {
        State = state, ProductId = "premium_monthly", ExpiresAt = _expiry, OrderId = "GPA.1",
        NeedsAcknowledgement = true, AccountId = _customerId.ToString()
    };

    private void GoogleSays(GooglePlayPurchase? purchase, string token = Token) =>
        _google.GetSubscriptionAsync(token, Arg.Any<CancellationToken>()).Returns(purchase);

    private Task<SubscriptionDto?> Register() =>
        Service().RegisterGooglePlayAsync(_customerId, new GooglePlayPurchaseRequest { PurchaseToken = Token });

    private StorePurchase Existing(DateTime? endDate = null, Guid? customerId = null, string token = Token)
    {
        var period = new Subscription
        {
            CustomerId = customerId ?? _customerId, SubscriptionPlanId = _plan.Id, SubscriptionPlan = _plan,
            EndDate = endDate ?? _expiry, PaymentId = "GPA.1", PaymentMethod = PaymentMethods.GooglePlay
        };
        var purchase = new StorePurchase
        {
            CustomerId = period.CustomerId, PurchaseToken = token, Subscription = period, SubscriptionId = period.Id,
            State = GooglePlayStates.Active, ExpiresAt = period.EndDate
        };
        _purchases.GetByTokenAsync(token).Returns(purchase);
        _purchases.GetDueAsync(Arg.Any<DateTime>(), Arg.Any<int>(), Arg.Any<CancellationToken>()).Returns([purchase]);
        return purchase;
    }

    [Fact]
    public async Task Mua_xong_thi_mo_goi_toi_dung_ngay_Google_noi_va_bao_da_giao()
    {
        GoogleSays(Google());

        var subscription = await Register();

        Assert.Equal(_expiry, subscription!.EndDate);
        Assert.Equal(_plan.Id, subscription.SubscriptionPlanId);
        Assert.Equal(PaymentMethods.GooglePlay, subscription.PaymentMethod);
        Assert.Equal(_customerId, _saved!.CustomerId);
        await _google.Received(1).AcknowledgeAsync("premium_monthly", Token, Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Google_khong_nhan_ra_ma_thi_khong_mo_goi()
    {
        GoogleSays(null);
        await Assert.ThrowsAsync<ArgumentException>(Register);
        Assert.Null(_saved);
    }

    [Fact]
    public async Task Chua_cau_hinh_thi_bao_chua_ban()
    {
        _options.ServiceAccountJson = "";
        await Assert.ThrowsAsync<ServiceUnavailableException>(Register);
    }

    [Theory]
    [InlineData(GooglePlayStates.Pending, true)]
    [InlineData(GooglePlayStates.OnHold, true)]
    [InlineData(GooglePlayStates.Paused, true)]
    [InlineData(GooglePlayStates.Expired, false)]
    public async Task Chua_duoc_dung_thi_khong_mo_goi_cung_khong_bao_da_giao(string state, bool checkAgain)
    {
        GoogleSays(Google(state));

        Assert.Null(await Register());
        Assert.Equal(checkAgain, _saved!.NextCheckAt is not null);
        await _google.DidNotReceiveWithAnyArgs().AcknowledgeAsync(default!, default!, default);
    }

    [Theory]
    [InlineData(GooglePlayStates.Canceled)]
    [InlineData(GooglePlayStates.InGracePeriod)]
    public async Task Da_huy_hoac_dang_cho_tra_thi_van_dung_toi_het_ky(string state)
    {
        GoogleSays(Google(state));
        Assert.NotNull(await Register());
    }

    [Fact]
    public async Task Ma_da_gan_voi_nguoi_khac_thi_tu_choi()
    {
        Existing(customerId: Guid.NewGuid());
        GoogleSays(Google());
        await Assert.ThrowsAsync<InvalidOperationException>(Register);
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task Mua_cho_tai_khoan_khac_thi_chi_nhan_khi_tai_khoan_do_da_xoa(bool ownerExists)
    {
        var owner = Guid.NewGuid();
        if (ownerExists) _customers.GetByIdAsync(owner).Returns(new Customer());
        GoogleSays(Google() with { AccountId = owner.ToString() });

        if (ownerExists) await Assert.ThrowsAsync<InvalidOperationException>(Register);
        else Assert.NotNull(await Register());
    }

    [Fact]
    public async Task Goi_khong_co_trong_bang_gia_thi_khong_bao_da_giao_de_Google_hoan_tien()
    {
        GoogleSays(Google() with { ProductId = "goi_la" });
        await Assert.ThrowsAsync<InvalidOperationException>(Register);
        await _google.DidNotReceiveWithAnyArgs().AcknowledgeAsync(default!, default!, default);
    }

    [Fact]
    public async Task Mua_thu_thi_khong_tinh_tien()
    {
        GoogleSays(Google() with { IsTest = true });
        Assert.Equal(0, (await Register())!.Amount);
    }

    [Fact]
    public async Task Bao_da_giao_bi_hong_thi_goi_van_mo_va_som_thu_lai()
    {
        GoogleSays(Google());
        _google.AcknowledgeAsync(default!, default!).ReturnsForAnyArgs(Task.FromException(new ServiceUnavailableException("x")));

        Assert.NotNull(await Register());
        Assert.True(_saved!.NextCheckAt < DateTime.UtcNow.AddMinutes(10));
    }

    [Fact]
    public async Task Gia_han_thi_them_mot_ky_moi()
    {
        var purchase = Existing(endDate: DateTime.UtcNow.AddMinutes(-1));
        var oldPeriod = purchase.Subscription!;
        GoogleSays(Google() with { OrderId = "GPA.1..0", NeedsAcknowledgement = false });

        await Service().RecheckDueInternalAsync();

        Assert.Equal("Expired", oldPeriod.Status);
        Assert.NotSame(oldPeriod, purchase.Subscription);
        Assert.Equal(_expiry, purchase.Subscription!.EndDate);
    }

    [Fact]
    public async Task Hoan_tien_thi_dong_goi_ngay()
    {
        var purchase = Existing();
        GoogleSays(Google(GooglePlayStates.Expired) with { ExpiresAt = DateTime.UtcNow.AddMinutes(-1) });

        await Service().RecheckDueInternalAsync();

        Assert.Equal("Expired", purchase.Subscription!.Status);
        Assert.True(purchase.Subscription.EndDate <= DateTime.UtcNow);
        Assert.Null(purchase.NextCheckAt);
    }

    [Fact]
    public async Task Khong_hoi_duoc_Google_thi_giu_goi_va_hoi_lai()
    {
        var purchase = Existing();
        _google.GetSubscriptionAsync(Token, Arg.Any<CancellationToken>()).ThrowsAsync(new ServiceUnavailableException("x"));

        await Service().RecheckDueInternalAsync();

        Assert.Equal("Active", purchase.Subscription!.Status);
        Assert.NotNull(purchase.NextCheckAt);
    }

    [Fact]
    public async Task Goi_con_han_ma_Google_bao_khong_co_thi_khong_cat()
    {
        var purchase = Existing();
        GoogleSays(null);

        await Service().RecheckDueInternalAsync();

        Assert.Equal("Active", purchase.Subscription!.Status);
        Assert.NotNull(purchase.NextCheckAt);
    }

    [Fact]
    public async Task Doi_goi_thi_ma_cu_het_hieu_luc()
    {
        var old = Existing(token: "ma-cu");
        GoogleSays(Google() with { LinkedPurchaseToken = "ma-cu" });

        await Register();

        Assert.Equal("Expired", old.Subscription!.Status);
        Assert.Null(old.NextCheckAt);
    }

    private sealed class Handler(HttpStatusCode status, string body) : HttpMessageHandler
    {
        public HttpRequestMessage? Request;

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Request = request;
            return Task.FromResult(new HttpResponseMessage(status) { Content = new StringContent(body) });
        }
    }

    private GooglePlayClient Client(Handler handler) => new(
        new HttpClient(handler) { BaseAddress = new Uri("https://androidpublisher.googleapis.com/") },
        _options, _ => Task.FromResult("khoa"));

    [Fact]
    public async Task Doc_dung_cau_tra_loi_cua_Google()
    {
        var handler = new Handler(HttpStatusCode.OK, """
            {
              "subscriptionState": "SUBSCRIPTION_STATE_ACTIVE",
              "acknowledgementState": "ACKNOWLEDGEMENT_STATE_PENDING",
              "linkedPurchaseToken": "cu",
              "testPurchase": {},
              "externalAccountIdentifiers": { "obfuscatedExternalAccountId": "khach" },
              "lineItems": [{
                "productId": "premium_monthly",
                "expiryTime": "2027-02-02T03:04:05.678Z",
                "latestSuccessfulOrderId": "GPA.9",
                "autoRenewingPlan": { "autoRenewEnabled": true }
              }]
            }
            """);

        var purchase = await Client(handler).GetSubscriptionAsync("a/b");

        Assert.Equal(new GooglePlayPurchase
        {
            State = GooglePlayStates.Active, ProductId = "premium_monthly", OrderId = "GPA.9",
            ExpiresAt = new DateTime(2027, 2, 2, 3, 4, 5, 678, DateTimeKind.Utc),
            NeedsAcknowledgement = true, LinkedPurchaseToken = "cu", AccountId = "khach", IsTest = true
        }, purchase);
        Assert.Equal(
            "/androidpublisher/v3/applications/com.supperapp.money_app/purchases/subscriptionsv2/tokens/a%2Fb",
            handler.Request!.RequestUri!.AbsolutePath);
    }

    [Theory]
    [InlineData(HttpStatusCode.NotFound, false)]
    [InlineData(HttpStatusCode.BadRequest, false)]
    [InlineData(HttpStatusCode.Unauthorized, true)]
    [InlineData(HttpStatusCode.InternalServerError, true)]
    public async Task Ma_sai_khac_voi_khong_hoi_duoc_Google(HttpStatusCode status, bool unavailable)
    {
        var client = Client(new Handler(status, ""));
        if (unavailable) await Assert.ThrowsAsync<ServiceUnavailableException>(() => client.GetSubscriptionAsync("x"));
        else Assert.Null(await client.GetSubscriptionAsync("x"));
    }

    [Fact]
    public void GooglePlayClient_dung_duoc_qua_DI()
    {
        var services = new ServiceCollection();
        services.AddSingleton(new GooglePlayOptions());
        services.AddHttpClient<IGooglePlayClient, GooglePlayClient>();

        Assert.NotNull(services.BuildServiceProvider().GetRequiredService<IGooglePlayClient>());
    }

    [Theory]
    [InlineData(600, -5, GooglePlayStates.Active)]
    [InlineData(600, 60, GooglePlayStates.Pending)]
    [InlineData(-1, -60, GooglePlayStates.Expired)]
    public async Task Cua_hang_gia_doc_trang_thai_tu_ma_mua(int expiresIn, int readyIn, string state)
    {
        var now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
        var purchase = await new FakeGooglePlayClient().GetSubscriptionAsync(
            $"thu|premium_monthly|{_customerId}|{now + expiresIn}|{now + readyIn}");

        Assert.Equal(state, purchase!.State);
        Assert.Equal("premium_monthly", purchase.ProductId);
        Assert.True(purchase.IsTest);
    }

    [Fact]
    public async Task Cua_hang_gia_doi_goi_thi_mang_theo_ma_cu()
    {
        var now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
        var old = $"thu|premium_monthly|{_customerId}|{now + 600}|{now - 5}";
        var client = new FakeGooglePlayClient();

        var purchase = await client.GetSubscriptionAsync($"thu|premium_yearly|{_customerId}|{now + 900}|{now}|{old}");

        Assert.Equal("premium_yearly", purchase!.ProductId);
        Assert.Equal(old, purchase.LinkedPurchaseToken);
        Assert.Null((await client.GetSubscriptionAsync(old))!.LinkedPurchaseToken);
    }

    [Theory]
    [InlineData("abc")]
    [InlineData("thu|a|b|x|1")]
    public async Task Cua_hang_gia_khong_nhan_ma_la(string token) =>
        Assert.Null(await new FakeGooglePlayClient().GetSubscriptionAsync(token));
}

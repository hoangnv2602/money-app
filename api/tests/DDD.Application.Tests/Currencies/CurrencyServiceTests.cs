using DDD.Abstractions;
using DDD.Common;
using DDD.Currencies;
using DDD.Exceptions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Currencies;

public class CurrencyServiceTests
{
    private readonly ICurrencyRepository _repository = Substitute.For<ICurrencyRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private CurrencyService CreateService() =>
        new(_repository, new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()));

    private void SignedInAsCustomer()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(Guid.NewGuid());
    }

    private void SignedInAsAdmin()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
    }

    private static Currency Vnd() => new() { Id = Guid.NewGuid(), Code = "VND", Name = "Việt Nam Đồng", Symbol = "₫", IsActive = true };

    [Fact]
    public async Task Any_signed_in_user_reads_the_active_list_without_needing_admin()
    {
        SignedInAsCustomer();
        _repository.GetActiveAsync().Returns(new List<Currency> { Vnd() });

        var result = await CreateService().GetActiveAsync();

        Assert.Single(result);
        Assert.Equal("VND", result[0].Code);
    }

    [Fact]
    public async Task A_customer_cannot_list_the_admin_view()
    {
        SignedInAsCustomer();

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().GetAllPagedAsync());
    }

    [Fact]
    public async Task A_customer_cannot_create_a_currency()
    {
        SignedInAsCustomer();
        var request = new CreateCurrencyRequest { Code = "GBP", Name = "Bảng Anh", Symbol = "£" };

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateAsync(request));
    }

    [Fact]
    public async Task An_admin_creates_a_currency_with_the_code_normalized_to_uppercase()
    {
        SignedInAsAdmin();
        _repository.GetByCodeAsync("GBP").Returns((Currency?)null);
        var request = new CreateCurrencyRequest { Code = "gbp", Name = "Bảng Anh", Symbol = "£" };

        var created = await CreateService().CreateAsync(request);

        Assert.Equal("GBP", created.Code);
        await _repository.Received(1).AddAsync(Arg.Is<Currency>(c => c.Code == "GBP"));
    }

    [Fact]
    public async Task Creating_a_currency_with_a_code_already_in_use_is_rejected()
    {
        SignedInAsAdmin();
        _repository.GetByCodeAsync("VND").Returns(Vnd());
        var request = new CreateCurrencyRequest { Code = "VND", Name = "Trùng mã", Symbol = "₫" };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(request));
    }

    [Fact]
    public async Task Updating_a_currency_that_does_not_exist_throws_not_found()
    {
        SignedInAsAdmin();
        _repository.GetByIdAsync(Arg.Any<Guid>()).Returns((Currency?)null);

        await Assert.ThrowsAsync<KeyNotFoundException>(
            () => CreateService().UpdateAsync(Guid.NewGuid(), new UpdateCurrencyRequest { Name = "X" }));
    }

    [Fact]
    public async Task Deactivating_a_currency_keeps_it_out_of_the_public_list_but_it_still_exists()
    {
        SignedInAsAdmin();
        var currency = Vnd();
        _repository.GetByIdAsync(currency.Id).Returns(currency);

        var updated = await CreateService().UpdateAsync(currency.Id, new UpdateCurrencyRequest { IsActive = false });

        Assert.False(updated.IsActive);
        await _repository.Received(1).UpdateAsync(Arg.Is<Currency>(c => c.IsActive == false));
    }

    [Fact]
    public async Task Deleting_a_currency_that_does_not_exist_throws_not_found()
    {
        SignedInAsAdmin();
        _repository.GetByIdAsync(Arg.Any<Guid>()).Returns((Currency?)null);

        await Assert.ThrowsAsync<KeyNotFoundException>(() => CreateService().DeleteAsync(Guid.NewGuid()));
    }
}

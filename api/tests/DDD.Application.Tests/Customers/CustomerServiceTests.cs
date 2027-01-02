using DDD.Abstractions.Infrastructure;
using DDD.Auth;
using DDD.Customers;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Customers;

public class CustomerServiceTests
{
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IRefreshTokenRepository _refreshTokens = Substitute.For<IRefreshTokenRepository>();

    private CustomerService CreateService() => new(
        _customers, Substitute.For<IWalletRepository>(), Substitute.For<IPasswordHasher>(), _refreshTokens);

    [Fact]
    public async Task Locking_a_customer_ends_their_sessions()
    {
        var customer = new Customer { Id = Guid.NewGuid(), Email = "a@test.local", IsActive = true };
        _customers.GetByIdAsync(customer.Id).Returns(customer);

        var result = await CreateService().SetActiveAsync(customer.Id, false);

        Assert.False(result.IsActive);
        await _customers.Received(1).UpdateAsync(Arg.Is<Customer>(c => !c.IsActive));
        await _refreshTokens.Received(1).DeleteByCustomerIdAsync(customer.Id);
    }

    [Fact]
    public async Task Unlocking_keeps_sessions_alone()
    {
        var customer = new Customer { Id = Guid.NewGuid(), Email = "a@test.local", IsActive = false };
        _customers.GetByIdAsync(customer.Id).Returns(customer);

        Assert.True((await CreateService().SetActiveAsync(customer.Id, true)).IsActive);
        await _refreshTokens.DidNotReceive().DeleteByCustomerIdAsync(Arg.Any<Guid>());
    }

    [Theory]
    [InlineData("")]
    [InlineData("12345")]
    public async Task Creating_a_customer_needs_a_real_password(string password)
    {
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateAsync(
            new CreateCustomerRequest { Email = "a@test.local", FullName = "A", Password = password }));
        await _customers.DidNotReceive().AddAsync(Arg.Any<Customer>());
    }
}

using DDD.Application.Category;
using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Category;
using DDD.Application.Contracts.Exceptions;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;
using CategoryEntity = DDD.Domain.Entities.Category;

namespace DDD.Application.Tests.Category;

/// <summary>
/// Categories are a catalog shared by every customer: anyone signed in may read them,
/// only the web admin may change them.
/// </summary>
public class CategoryServiceTests
{
    private readonly ICategoryGroupRepository _groups = Substitute.For<ICategoryGroupRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly IBookRepository _books = Substitute.For<IBookRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private CategoryService CreateService() =>
        new(_groups, _categories, new ResourceGuard(_currentUser, _books, _wallets));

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

    [Fact]
    public async Task A_customer_may_read_the_catalog()
    {
        SignedInAsCustomer();
        _categories.GetAllAsync().Returns(new List<CategoryEntity>());

        var categories = await CreateService().GetAllCategoriesAsync();

        Assert.Empty(categories);
    }

    [Fact]
    public async Task A_customer_may_not_create_a_category()
    {
        SignedInAsCustomer();
        var request = new CreateCategoryRequest { Name = "Tự thêm", CategoryGroupId = Guid.NewGuid() };

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateCategoryAsync(request));

        await _categories.DidNotReceive().AddAsync(Arg.Any<CategoryEntity>());
    }

    [Fact]
    public async Task A_customer_may_not_delete_a_category()
    {
        SignedInAsCustomer();

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().DeleteCategoryAsync(Guid.NewGuid()));

        await _categories.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task An_admin_may_create_a_category()
    {
        SignedInAsAdmin();
        var request = new CreateCategoryRequest { Name = "Ăn uống", CategoryGroupId = Guid.NewGuid() };

        await CreateService().CreateCategoryAsync(request);

        await _categories.Received(1).AddAsync(Arg.Is<CategoryEntity>(c => c.Name == "Ăn uống"));
    }
}

using DDD.Application.Category;
using DDD.Application.Common;
using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Category;
using DDD.Application.Contracts.Exceptions;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using NSubstitute;
using CategoryEntity = DDD.Domain.Entities.Category;

namespace DDD.Application.Tests.Category;

/// <summary>
/// Danh mục hệ thống (CustomerId null) do admin quản lý và ai cũng đọc được;
/// danh mục riêng thì chỉ chủ của nó đọc/sửa/xoá được.
/// </summary>
public class CategoryServiceTests
{
    private static readonly Guid CustomerId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    private static readonly Guid OtherCustomerId = Guid.Parse("22222222-2222-2222-2222-222222222222");

    private readonly ICategoryGroupRepository _groups = Substitute.For<ICategoryGroupRepository>();
    private readonly ICategoryRepository _categories = Substitute.For<ICategoryRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private CategoryService CreateService() =>
        new(_groups, _categories, new ResourceGuard(_currentUser, _wallets));

    private void SignedInAsCustomer(Guid? customerId = null)
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(false);
        _currentUser.CustomerId.Returns(customerId ?? CustomerId);
    }

    private void SignedInAsAdmin()
    {
        _currentUser.IsAuthenticated.Returns(true);
        _currentUser.IsAdmin.Returns(true);
        _currentUser.CustomerId.Returns((Guid?)null);
    }

    private static CategoryEntity SystemCategory(Guid id) => new()
    {
        Id = id,
        CustomerId = null,
        Name = "Ăn uống",
        TransactionType = TransactionType.Expense
    };

    private static CategoryEntity PrivateCategory(Guid id, Guid ownerId) => new()
    {
        Id = id,
        CustomerId = ownerId,
        Name = "Cà phê",
        TransactionType = TransactionType.Expense
    };

    [Fact]
    public async Task A_customer_reads_the_catalog_scoped_to_themselves()
    {
        SignedInAsCustomer();
        _categories.GetVisibleAsync(CustomerId).Returns(new List<CategoryEntity>());

        await CreateService().GetAllCategoriesAsync();

        await _categories.Received(1).GetVisibleAsync(CustomerId);
    }

    [Fact]
    public async Task An_admin_reads_every_category()
    {
        SignedInAsAdmin();
        _categories.GetVisibleAsync(null).Returns(new List<CategoryEntity>());

        await CreateService().GetAllCategoriesAsync();

        await _categories.Received(1).GetVisibleAsync(null);
    }

    [Fact]
    public async Task A_customer_creates_a_category_owned_by_themselves()
    {
        SignedInAsCustomer();
        var request = new CreateCategoryRequest
        {
            Name = "Cà phê",
            CategoryGroupId = Guid.NewGuid(),
            TransactionType = (int)TransactionType.Expense
        };

        var created = await CreateService().CreateCategoryAsync(request);

        Assert.Equal(CustomerId, created.CustomerId);
        Assert.False(created.IsSystem);
        await _categories.Received(1).AddAsync(Arg.Is<CategoryEntity>(c => c.CustomerId == CustomerId));
    }

    [Fact]
    public async Task An_admin_creates_a_shared_system_category()
    {
        SignedInAsAdmin();
        var request = new CreateCategoryRequest
        {
            Name = "Ăn uống",
            CategoryGroupId = Guid.NewGuid(),
            TransactionType = (int)TransactionType.Expense
        };

        var created = await CreateService().CreateCategoryAsync(request);

        Assert.Null(created.CustomerId);
        Assert.True(created.IsSystem);
        await _categories.Received(1).AddAsync(Arg.Is<CategoryEntity>(c => c.CustomerId == null));
    }

    [Fact]
    public async Task A_customer_may_not_edit_a_system_category()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(SystemCategory(id));

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().UpdateCategoryAsync(id, new UpdateCategoryRequest { Name = "Đổi tên" }));

        await _categories.DidNotReceive().UpdateAsync(Arg.Any<CategoryEntity>());
    }

    [Fact]
    public async Task A_customer_may_edit_their_own_category()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, CustomerId));

        var updated = await CreateService().UpdateCategoryAsync(id, new UpdateCategoryRequest { Name = "Cafe" });

        Assert.Equal("Cafe", updated.Name);
        await _categories.Received(1).UpdateAsync(Arg.Any<CategoryEntity>());
    }

    [Fact]
    public async Task A_customer_may_not_edit_someone_elses_category()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, OtherCustomerId));

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().UpdateCategoryAsync(id, new UpdateCategoryRequest { Name = "Đổi tên" }));
    }

    [Fact]
    public async Task A_category_in_use_may_not_be_deleted()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, CustomerId));
        _categories.IsInUseAsync(id).Returns(true);

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().DeleteCategoryAsync(id));

        await _categories.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Fact]
    public async Task An_unused_private_category_is_deleted()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, CustomerId));
        _categories.IsInUseAsync(id).Returns(false);

        await CreateService().DeleteCategoryAsync(id);

        await _categories.Received(1).DeleteAsync(id);
    }

    [Fact]
    public async Task A_customer_may_not_create_a_category_group()
    {
        SignedInAsCustomer();

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateCategoryGroupAsync(
            new CreateCategoryGroupRequest { Name = "Nhóm lạ" }));

        await _groups.DidNotReceive().AddAsync(Arg.Any<CategoryGroup>());
    }

    [Fact]
    public async Task Creating_a_category_with_a_transfer_type_is_rejected()
    {
        SignedInAsCustomer();
        var request = new CreateCategoryRequest
        {
            Name = "Chuyển tiền",
            CategoryGroupId = Guid.NewGuid(),
            TransactionType = (int)TransactionType.TransferOut
        };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateCategoryAsync(request));
    }
}

using DDD.Subscriptions;
using DDD.Abstractions;
using DDD.Categories;
using DDD.Common;
using DDD.Exceptions;
using DDD.Transactions;
using DDD.Wallets;
using NSubstitute;

namespace DDD.Application.Tests.Categories;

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
    private readonly ISubscriptionRepository _subscriptions = Substitute.For<ISubscriptionRepository>();
    private readonly ICurrentUser _currentUser = Substitute.For<ICurrentUser>();

    private CategoryService CreateService() =>
        new(_groups, _categories, new PlanLimitService(_subscriptions, _wallets), new ResourceGuard(_currentUser, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()));

    /// <summary>Các ca ở đây nói về luật danh mục nên mặc định có gói; hạn mức có ca riêng.</summary>
    public CategoryServiceTests() => _subscriptions
        .GetActiveByCustomerIdAsync(Arg.Any<Guid>(), SubscriptionPlanCategories.App)
        .Returns(new Subscription { EndDate = DateTime.UtcNow.AddDays(1) });

    [Fact]
    public async Task Goi_mien_phi_khong_tao_duoc_danh_muc_chi_nhung_van_tao_duoc_danh_muc_thu()
    {
        SignedInAsCustomer();
        _subscriptions.GetActiveByCustomerIdAsync(CustomerId, Arg.Any<string>()).Returns((Subscription?)null);
        CreateCategoryRequest Request(TransactionType type) =>
            new() { Name = "Mới", CategoryGroupId = Guid.NewGuid(), TransactionType = (int)type };

        await Assert.ThrowsAsync<PlanLimitReachedException>(
            () => CreateService().CreateCategoryAsync(Request(TransactionType.Expense)));
        await _categories.DidNotReceive().AddAsync(Arg.Any<Category>());

        await CreateService().CreateCategoryAsync(Request(TransactionType.Income));
        await _categories.Received(1).AddAsync(Arg.Any<Category>());
    }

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

    private static Category SystemCategory(Guid id) => new()
    {
        Id = id,
        CustomerId = null,
        Name = "Ăn uống",
        TransactionType = TransactionType.Expense
    };

    private static Category PrivateCategory(Guid id, Guid ownerId) => new()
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
        _categories.GetVisibleAsync(CustomerId).Returns(new List<Category>());

        await CreateService().GetAllCategoriesAsync();

        await _categories.Received(1).GetVisibleAsync(CustomerId);
    }

    [Fact]
    public async Task An_admin_reads_every_category()
    {
        SignedInAsAdmin();
        _categories.GetVisibleAsync(null).Returns(new List<Category>());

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
        await _categories.Received(1).AddAsync(Arg.Is<Category>(c => c.CustomerId == CustomerId));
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
        await _categories.Received(1).AddAsync(Arg.Is<Category>(c => c.CustomerId == null));
    }

    [Fact]
    public async Task A_customer_may_not_edit_a_system_category()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(SystemCategory(id));

        await Assert.ThrowsAsync<ForbiddenAccessException>(
            () => CreateService().UpdateCategoryAsync(id, new UpdateCategoryRequest { Name = "Đổi tên" }));

        await _categories.DidNotReceive().UpdateAsync(Arg.Any<Category>());
    }

    [Fact]
    public async Task A_customer_may_edit_their_own_category()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, CustomerId));

        var updated = await CreateService().UpdateCategoryAsync(id, new UpdateCategoryRequest { Name = "Cafe" });

        Assert.Equal("Cafe", updated.Name);
        await _categories.Received(1).UpdateAsync(Arg.Any<Category>());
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

    [Fact]
    public async Task Creating_a_child_category_under_a_valid_parent_succeeds()
    {
        SignedInAsCustomer();
        var groupId = Guid.NewGuid();
        var parentId = Guid.NewGuid();
        _categories.GetByIdAsync(parentId).Returns(new Category
        {
            Id = parentId,
            CustomerId = null,
            Name = "Ăn uống",
            CategoryGroupId = groupId,
            TransactionType = TransactionType.Expense
        });

        var request = new CreateCategoryRequest
        {
            Name = "Ăn sáng",
            CategoryGroupId = groupId,
            TransactionType = (int)TransactionType.Expense,
            ParentCategoryId = parentId
        };

        var created = await CreateService().CreateCategoryAsync(request);

        Assert.Equal(parentId, created.ParentCategoryId);
    }

    [Fact]
    public async Task Nesting_a_category_under_a_category_that_already_has_a_parent_is_rejected()
    {
        SignedInAsCustomer();
        var groupId = Guid.NewGuid();
        var grandparentId = Guid.NewGuid();
        var parentId = Guid.NewGuid();
        _categories.GetByIdAsync(parentId).Returns(new Category
        {
            Id = parentId,
            CustomerId = null,
            Name = "Ăn sáng",
            CategoryGroupId = groupId,
            ParentCategoryId = grandparentId,
            TransactionType = TransactionType.Expense
        });

        var request = new CreateCategoryRequest
        {
            Name = "Bánh mì",
            CategoryGroupId = groupId,
            TransactionType = (int)TransactionType.Expense,
            ParentCategoryId = parentId
        };

        // Tối đa 2 cấp: cha đã là con của một danh mục khác thì không lồng thêm được nữa.
        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateCategoryAsync(request));
        await _categories.DidNotReceive().AddAsync(Arg.Any<Category>());
    }

    [Fact]
    public async Task A_child_category_must_share_its_parents_group()
    {
        SignedInAsCustomer();
        var parentId = Guid.NewGuid();
        _categories.GetByIdAsync(parentId).Returns(new Category
        {
            Id = parentId,
            CustomerId = null,
            Name = "Ăn uống",
            CategoryGroupId = Guid.NewGuid(),
            TransactionType = TransactionType.Expense
        });

        var request = new CreateCategoryRequest
        {
            Name = "Ăn sáng",
            CategoryGroupId = Guid.NewGuid(), // Nhóm khác với cha.
            TransactionType = (int)TransactionType.Expense,
            ParentCategoryId = parentId
        };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateCategoryAsync(request));
    }

    [Fact]
    public async Task A_child_category_must_share_its_parents_transaction_type()
    {
        SignedInAsCustomer();
        var groupId = Guid.NewGuid();
        var parentId = Guid.NewGuid();
        _categories.GetByIdAsync(parentId).Returns(new Category
        {
            Id = parentId,
            CustomerId = null,
            Name = "Lương",
            CategoryGroupId = groupId,
            TransactionType = TransactionType.Income
        });

        var request = new CreateCategoryRequest
        {
            Name = "Ăn sáng",
            CategoryGroupId = groupId,
            TransactionType = (int)TransactionType.Expense, // Khác loại với cha.
            ParentCategoryId = parentId
        };

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateCategoryAsync(request));
    }

    [Fact]
    public async Task Updating_with_an_empty_guid_clears_the_parent()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        var category = PrivateCategory(id, CustomerId);
        category.ParentCategoryId = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(category);

        var updated = await CreateService().UpdateCategoryAsync(
            id, new UpdateCategoryRequest { ParentCategoryId = Guid.Empty });

        Assert.Null(updated.ParentCategoryId);
    }

    [Fact]
    public async Task A_category_with_children_may_not_be_nested_under_another_parent()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, CustomerId));
        _categories.HasChildrenAsync(id).Returns(true);

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().UpdateCategoryAsync(
            id, new UpdateCategoryRequest { ParentCategoryId = Guid.NewGuid() }));

        await _categories.DidNotReceive().UpdateAsync(Arg.Any<Category>());
    }

    [Fact]
    public async Task A_category_with_children_may_not_be_deleted()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, CustomerId));
        _categories.IsInUseAsync(id).Returns(false);
        _categories.HasChildrenAsync(id).Returns(true);

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateService().DeleteCategoryAsync(id));

        await _categories.DidNotReceive().DeleteAsync(Arg.Any<Guid>());
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    public async Task A_category_needs_a_name(string name)
    {
        SignedInAsCustomer();

        await Assert.ThrowsAsync<ArgumentException>(() => CreateService().CreateCategoryAsync(
            new CreateCategoryRequest { Name = name, TransactionType = (int)TransactionType.Expense }));

        await _categories.DidNotReceive().AddAsync(Arg.Any<Category>());
    }

    [Fact]
    public async Task Sending_the_same_offline_category_twice_creates_it_once()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        var request = new CreateCategoryRequest { Id = id, Name = "Cà phê", TransactionType = 2 };

        var first = await CreateService().CreateCategoryAsync(request);
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, CustomerId));
        var second = await CreateService().CreateCategoryAsync(request);

        Assert.Equal(id, first.Id);
        Assert.Equal(id, second.Id);
        await _categories.Received(1).AddAsync(Arg.Any<Category>());
    }

    [Fact]
    public async Task A_client_id_belonging_to_someone_else_is_refused()
    {
        SignedInAsCustomer();
        var id = Guid.NewGuid();
        _categories.GetByIdAsync(id).Returns(PrivateCategory(id, OtherCustomerId));

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => CreateService().CreateCategoryAsync(
            new CreateCategoryRequest { Id = id, Name = "Cà phê", TransactionType = 2 }));
    }

    [Fact]
    public async Task Creating_with_an_empty_guid_parent_creates_a_top_level_category()
    {
        SignedInAsCustomer();

        await CreateService().CreateCategoryAsync(new CreateCategoryRequest
        {
            Name = "Cà phê", TransactionType = 2, ParentCategoryId = Guid.Empty
        });

        await _categories.Received(1).AddAsync(Arg.Is<Category>(c => c.ParentCategoryId == null));
    }

    private Category Stored(Category category)
    {
        _categories.GetByIdAsync(category.Id).Returns(category);
        return category;
    }

    private Task<CategoryDto> MergeAsync(Category source, Category target) =>
        CreateService().MergeCategoryAsync(source.Id, new MergeCategoryRequest { TargetCategoryId = target.Id });

    [Fact]
    public async Task Gop_danh_muc_rieng_vao_danh_muc_he_thong()
    {
        SignedInAsCustomer();
        var source = Stored(PrivateCategory(Guid.NewGuid(), CustomerId));
        var target = Stored(SystemCategory(Guid.NewGuid()));

        var result = await MergeAsync(source, target);

        Assert.Equal(target.Id, result.Id);
        await _categories.Received(1).MergeAsync(source, target);
    }

    [Fact]
    public async Task Khong_gop_duoc_danh_muc_he_thong_hay_danh_muc_cua_nguoi_khac()
    {
        SignedInAsCustomer();
        var mine = Stored(PrivateCategory(Guid.NewGuid(), CustomerId));
        var system = Stored(SystemCategory(Guid.NewGuid()));
        var others = Stored(PrivateCategory(Guid.NewGuid(), OtherCustomerId));

        await Assert.ThrowsAnyAsync<Exception>(() => MergeAsync(system, mine));
        await Assert.ThrowsAnyAsync<Exception>(() => MergeAsync(others, mine));
        await Assert.ThrowsAsync<ArgumentException>(() => MergeAsync(mine, others));
        await Assert.ThrowsAsync<ArgumentException>(() => MergeAsync(mine, mine));
        await _categories.DidNotReceiveWithAnyArgs().MergeAsync(default!, default!);
    }

    [Fact]
    public async Task Khong_gop_khac_loai_hoac_lam_danh_muc_long_ba_cap()
    {
        SignedInAsCustomer();
        var source = Stored(PrivateCategory(Guid.NewGuid(), CustomerId));
        var income = SystemCategory(Guid.NewGuid());
        income.TransactionType = TransactionType.Income;
        Stored(income);
        var child = SystemCategory(Guid.NewGuid());
        child.ParentCategoryId = Guid.NewGuid();
        Stored(child);

        await Assert.ThrowsAsync<ArgumentException>(() => MergeAsync(source, income));

        _categories.HasChildrenAsync(source.Id).Returns(true);
        await Assert.ThrowsAsync<ArgumentException>(() => MergeAsync(source, child));

        _categories.HasChildrenAsync(source.Id).Returns(false);
        await MergeAsync(source, child);
        await _categories.Received(1).MergeAsync(source, child);
    }
}

using Api.Src.Application.Budget.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Shared.Application.Common;
using BudgetEntity = Api.Src.Domain.Entities.Budget;
using CategoryEntity = Api.Src.Domain.Entities.Category;

namespace Api.Src.Application.Budget.Services;

public interface IBudgetService
{
    Task<Result<BudgetDto>> CreateAsync(CreateBudgetRequest request, CancellationToken ct = default);
    Task<Result<BudgetDto>> UpdateAsync(int id, UpdateBudgetRequest request, CancellationToken ct = default);
    Task<Result<BudgetPagedResult>> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<Result<BudgetDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result<IEnumerable<BudgetDto>>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default);
}

public class BudgetService : IBudgetService
{
    private readonly IBudgetRepository _budgetRepository;
    private readonly ICustomerRepository _customerRepository;
    private readonly ICategoryRepository _categoryRepository;

    public BudgetService(
        IBudgetRepository budgetRepository,
        ICustomerRepository customerRepository,
        ICategoryRepository categoryRepository)
    {
        _budgetRepository = budgetRepository;
        _customerRepository = customerRepository;
        _categoryRepository = categoryRepository;
    }

    public async Task<Result<BudgetDto>> CreateAsync(CreateBudgetRequest request, CancellationToken ct = default)
    {
        // Validate customer exists
        var customer = await _customerRepository.GetByIdAsync(request.CustomerId, ct);
        if (customer == null)
        {
            return Result<BudgetDto>.Failure("Customer không tìm thấy", "CUSTOMER_NOT_FOUND");
        }

        // Validate category exists
        var category = await _categoryRepository.GetByIdAsync(request.CategoryId, ct);
        if (category == null)
        {
            return Result<BudgetDto>.Failure("Category không tìm thấy", "CATEGORY_NOT_FOUND");
        }

        // Check if budget already exists for this customer/category/period
        var existing = await _budgetRepository.GetByCustomerAndCategoryAsync(
            request.CustomerId, request.CategoryId, request.PeriodType, ct);
        if (existing != null)
        {
            return Result<BudgetDto>.Failure("Budget đã tồn tại cho category này trong period hiện tại", "DUPLICATE_BUDGET");
        }

        // Calculate period dates
        var (periodStart, periodEnd) = CalculatePeriodDates(request.PeriodType);

        var budget = new BudgetEntity
        {
            CustomerId = request.CustomerId,
            CategoryId = request.CategoryId,
            PeriodType = request.PeriodType.ToUpper(),
            Amount = request.Amount,
            Spent = 0,
            PeriodStart = periodStart,
            PeriodEnd = periodEnd,
            IsActive = true,
            AlertAt = request.AlertAt,
            IsAlertEnabled = request.IsAlertEnabled,
            IsAlertSent = false,
            CreationTime = DateTime.UtcNow
        };

        await _budgetRepository.AddAsync(budget, ct);

        return Result<BudgetDto>.Success(MapToDto(budget, customer.FullName, category));
    }

    public async Task<Result<BudgetDto>> UpdateAsync(int id, UpdateBudgetRequest request, CancellationToken ct = default)
    {
        var budget = await _budgetRepository.GetByIdAsync(id, ct);
        if (budget == null)
        {
            return Result<BudgetDto>.Failure("Budget không tìm thấy", "NOT_FOUND");
        }

        if (request.Amount.HasValue)
            budget.Amount = request.Amount.Value;
        if (request.AlertAt.HasValue)
            budget.AlertAt = request.AlertAt.Value;
        if (request.IsAlertEnabled.HasValue)
            budget.IsAlertEnabled = request.IsAlertEnabled.Value;
        if (request.IsActive.HasValue)
            budget.IsActive = request.IsActive.Value;

        await _budgetRepository.UpdateAsync(budget, ct);

        var customer = await _customerRepository.GetByIdAsync(budget.CustomerId, ct);
        var category = await _categoryRepository.GetByIdAsync(budget.CategoryId, ct);

        return Result<BudgetDto>.Success(MapToDto(budget, customer?.FullName ?? "", category!));
    }

    public async Task<Result<BudgetPagedResult>> GetAllAsync(
        int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var (budgets, total) = await _budgetRepository.GetAllAsync(page, pageSize, search, ct);
        var budgetDtos = budgets.Select(b => new BudgetListDto
        {
            Id = b.Id,
            CustomerId = b.CustomerId,
            CustomerName = b.Customer.FullName,
            CategoryId = b.CategoryId,
            CategoryName = b.Category.Name,
            CategoryGroupName = b.Category.CategoryGroup.Name,
            PeriodType = b.PeriodType,
            Amount = b.Amount,
            Spent = b.Spent,
            UsagePercentage = b.UsagePercentage,
            IsActive = b.IsActive,
            CreationTime = b.CreationTime
        });

        return Result<BudgetPagedResult>.Success(new BudgetPagedResult
        {
            Budgets = budgetDtos,
            Total = total,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Result<BudgetDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var budget = await _budgetRepository.GetByIdAsync(id, ct);
        if (budget == null)
        {
            return Result<BudgetDto>.Failure("Budget không tìm thấy", "NOT_FOUND");
        }

        return Result<BudgetDto>.Success(MapToDto(budget, budget.Customer.FullName, budget.Category));
    }

    public async Task<Result<IEnumerable<BudgetDto>>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        var budgets = await _budgetRepository.GetByCustomerIdAsync(customerId, ct);
        return Result<IEnumerable<BudgetDto>>.Success(
            budgets.Select(b => MapToDto(b, b.Customer.FullName, b.Category))
        );
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var budget = await _budgetRepository.GetByIdAsync(id, ct);
        if (budget == null)
        {
            return Result.Failure("Budget không tìm thấy", "NOT_FOUND");
        }

        await _budgetRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default)
    {
        var budget = await _budgetRepository.GetByIdAsync(id, ct);
        if (budget == null)
        {
            return Result.Failure("Budget không tìm thấy", "NOT_FOUND");
        }

        budget.IsActive = isActive;
        await _budgetRepository.UpdateAsync(budget, ct);

        return Result.Success();
    }

    private static (DateTime start, DateTime end) CalculatePeriodDates(string periodType)
    {
        var now = DateTime.UtcNow;
        DateTime periodStart;
        DateTime periodEnd;

        switch (periodType.ToUpper())
        {
            case "WEEKLY":
                // Start of current week (Monday)
                var daysToSubtract = ((int)now.DayOfWeek - 1 + 7) % 7;
                periodStart = now.Date.AddDays(-daysToSubtract);
                periodEnd = periodStart.AddDays(7).AddSeconds(-1);
                break;

            case "YEARLY":
                periodStart = new DateTime(now.Year, 1, 1, 0, 0, 0, DateTimeKind.Utc);
                periodEnd = new DateTime(now.Year, 12, 31, 23, 59, 59, DateTimeKind.Utc);
                break;

            case "MONTHLY":
            default:
                periodStart = new DateTime(now.Year, now.Month, 1, 0, 0, 0, DateTimeKind.Utc);
                periodEnd = periodStart.AddMonths(1).AddSeconds(-1);
                break;
        }

        return (periodStart, periodEnd);
    }

    private static BudgetDto MapToDto(BudgetEntity budget, string customerName, CategoryEntity category)
    {
        return new BudgetDto
        {
            Id = budget.Id,
            CustomerId = budget.CustomerId,
            CustomerName = customerName,
            CustomerEmail = budget.Customer?.Email ?? "",
            CategoryId = budget.CategoryId,
            CategoryName = category.Name,
            CategoryGroupName = category.CategoryGroup.Name,
            PeriodType = budget.PeriodType,
            Amount = budget.Amount,
            Spent = budget.Spent,
            Remaining = budget.Remaining,
            UsagePercentage = budget.UsagePercentage,
            PeriodStart = budget.PeriodStart,
            PeriodEnd = budget.PeriodEnd,
            IsActive = budget.IsActive,
            AlertAt = budget.AlertAt,
            IsAlertEnabled = budget.IsAlertEnabled,
            IsAlertSent = budget.IsAlertSent,
            LastAlertAt = budget.LastAlertAt,
            CreationTime = budget.CreationTime
        };
    }
}
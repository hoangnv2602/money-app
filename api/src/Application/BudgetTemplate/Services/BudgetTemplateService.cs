using Api.Src.Application.BudgetTemplate.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Shared.Application.Common;
using BudgetTemplateEntity = Api.Src.Domain.Entities.BudgetTemplate;

namespace Api.Src.Application.BudgetTemplate.Services;

public interface IBudgetTemplateService
{
    Task<Result<BudgetTemplateDto>> CreateAsync(CreateBudgetTemplateRequest request, CancellationToken ct = default);
    Task<Result<BudgetTemplateDto>> UpdateAsync(int id, UpdateBudgetTemplateRequest request, CancellationToken ct = default);
    Task<Result<BudgetTemplatePagedResult>> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<Result<BudgetTemplateDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default);
}

public class BudgetTemplateService : IBudgetTemplateService
{
    private readonly IBudgetTemplateRepository _budgetTemplateRepository;

    public BudgetTemplateService(IBudgetTemplateRepository budgetTemplateRepository)
    {
        _budgetTemplateRepository = budgetTemplateRepository;
    }

    public async Task<Result<BudgetTemplateDto>> CreateAsync(CreateBudgetTemplateRequest request, CancellationToken ct = default)
    {
        var budgetTemplate = new BudgetTemplateEntity
        {
            Name = request.Name,
            PeriodType = request.PeriodType.ToUpper(),
            Amount = request.Amount,
            AlertAt = request.AlertAt,
            IsAlertEnabled = request.IsAlertEnabled,
            IsActive = true,
            CreationTime = DateTime.UtcNow
        };

        await _budgetTemplateRepository.AddAsync(budgetTemplate, ct);

        return Result<BudgetTemplateDto>.Success(MapToDto(budgetTemplate));
    }

    public async Task<Result<BudgetTemplateDto>> UpdateAsync(int id, UpdateBudgetTemplateRequest request, CancellationToken ct = default)
    {
        var budgetTemplate = await _budgetTemplateRepository.GetByIdAsync(id, ct);
        if (budgetTemplate == null)
        {
            return Result<BudgetTemplateDto>.Failure("Budget template không tìm thấy", "NOT_FOUND");
        }

        if (!string.IsNullOrEmpty(request.Name))
            budgetTemplate.Name = request.Name;
        if (!string.IsNullOrEmpty(request.PeriodType))
            budgetTemplate.PeriodType = request.PeriodType.ToUpper();
        if (request.Amount.HasValue)
            budgetTemplate.Amount = request.Amount.Value;
        if (request.AlertAt.HasValue)
            budgetTemplate.AlertAt = request.AlertAt.Value;
        if (request.IsAlertEnabled.HasValue)
            budgetTemplate.IsAlertEnabled = request.IsAlertEnabled.Value;
        if (request.IsActive.HasValue)
            budgetTemplate.IsActive = request.IsActive.Value;

        await _budgetTemplateRepository.UpdateAsync(budgetTemplate, ct);

        return Result<BudgetTemplateDto>.Success(MapToDto(budgetTemplate));
    }

    public async Task<Result<BudgetTemplatePagedResult>> GetAllAsync(
        int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var (budgets, total) = await _budgetTemplateRepository.GetAllAsync(page, pageSize, search, ct);

        return Result<BudgetTemplatePagedResult>.Success(new BudgetTemplatePagedResult
        {
            Budgets = budgets.Select(MapToDto),
            Total = total,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Result<BudgetTemplateDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var budgetTemplate = await _budgetTemplateRepository.GetByIdAsync(id, ct);
        if (budgetTemplate == null)
        {
            return Result<BudgetTemplateDto>.Failure("Budget template không tìm thấy", "NOT_FOUND");
        }

        return Result<BudgetTemplateDto>.Success(MapToDto(budgetTemplate));
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var budgetTemplate = await _budgetTemplateRepository.GetByIdAsync(id, ct);
        if (budgetTemplate == null)
        {
            return Result.Failure("Budget template không tìm thấy", "NOT_FOUND");
        }

        await _budgetTemplateRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default)
    {
        var budgetTemplate = await _budgetTemplateRepository.GetByIdAsync(id, ct);
        if (budgetTemplate == null)
        {
            return Result.Failure("Budget template không tìm thấy", "NOT_FOUND");
        }

        budgetTemplate.IsActive = isActive;
        await _budgetTemplateRepository.UpdateAsync(budgetTemplate, ct);

        return Result.Success();
    }

    private static BudgetTemplateDto MapToDto(BudgetTemplateEntity budgetTemplate)
    {
        return new BudgetTemplateDto
        {
            Id = budgetTemplate.Id,
            Name = budgetTemplate.Name,
            PeriodType = budgetTemplate.PeriodType,
            Amount = budgetTemplate.Amount,
            AlertAt = budgetTemplate.AlertAt,
            IsAlertEnabled = budgetTemplate.IsAlertEnabled,
            IsActive = budgetTemplate.IsActive,
            CreationTime = budgetTemplate.CreationTime
        };
    }
}
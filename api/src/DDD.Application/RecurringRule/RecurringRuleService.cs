using DDD.Application.Common;
using DDD.Application.Contracts.Book;
using DDD.Application.Contracts.RecurringRule;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.RecurringRule;

public class RecurringRuleService : IRecurringRuleService
{
    private readonly IRecurringRuleRepository _ruleRepository;
    private readonly IBookTransactionRepository _transactionRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly ResourceGuard _guard;

    public RecurringRuleService(
        IRecurringRuleRepository ruleRepository,
        IBookTransactionRepository transactionRepository,
        IWalletRepository walletRepository,
        ResourceGuard guard)
    {
        _ruleRepository = ruleRepository;
        _transactionRepository = transactionRepository;
        _walletRepository = walletRepository;
        _guard = guard;
    }

    public async Task<List<RecurringRuleDto>> GetByCustomerIdAsync(Guid customerId)
    {
        _guard.EnsureCustomer(customerId);

        var rules = await _ruleRepository.GetByCustomerIdAsync(customerId);
        return rules.Select(MapToDto).ToList();
    }

    public async Task<RecurringRuleDto?> GetByIdAsync(Guid id)
    {
        var rule = await _ruleRepository.GetByIdAsync(id);
        if (rule == null) return null;

        _guard.EnsureCustomer(rule.CustomerId);
        return MapToDto(rule);
    }

    public async Task<RecurringRuleDto> CreateAsync(Guid customerId, CreateRecurringRuleRequest request)
    {
        _guard.EnsureCustomer(customerId);

        var rule = new Domain.Entities.RecurringRule
        {
            CustomerId = customerId,
            CategoryId = request.CategoryId,
            WalletId = request.WalletId,
            Description = request.Description,
            Amount = request.Amount,
            TransactionType = request.TransactionType,
            FrequencyDays = request.FrequencyDays,
            NextRunDate = request.StartDate,
            EndDate = request.EndDate,
            DayOfMonth = request.DayOfMonth,
            IsActive = true
        };

        await _ruleRepository.AddAsync(rule);
        return MapToDto(rule);
    }

    public async Task<RecurringRuleDto> UpdateAsync(Guid id, UpdateRecurringRuleRequest request)
    {
        var rule = await _ruleRepository.GetByIdAsync(id)
            ?? throw new InvalidOperationException("Recurring rule not found");

        _guard.EnsureCustomer(rule.CustomerId);

        if (request.Description != null)
            rule.Description = request.Description;
        if (request.Amount.HasValue)
            rule.Amount = request.Amount.Value;
        if (request.FrequencyDays.HasValue)
            rule.FrequencyDays = request.FrequencyDays.Value;
        if (request.IsActive.HasValue)
            rule.IsActive = request.IsActive.Value;

        await _ruleRepository.UpdateAsync(rule);
        return MapToDto(rule);
    }

    public async Task DeleteAsync(Guid id)
    {
        var rule = await _ruleRepository.GetByIdAsync(id)
            ?? throw new InvalidOperationException("Recurring rule not found");

        _guard.EnsureCustomer(rule.CustomerId);
        await _ruleRepository.DeleteAsync(id);
    }

    /// <summary>Batch job endpoint: generates transactions for every customer, admin only.</summary>
    public async Task<List<BookTransactionDto>> ProcessDueRulesAsync()
    {
        _guard.EnsureAdmin();

        var dueRules = await _ruleRepository.GetActiveRulesDueAsync(DateTime.UtcNow);
        var generatedTransactions = new List<BookTransactionDto>();

        foreach (var rule in dueRules)
        {
            var transaction = new Domain.Entities.BookTransaction
            {
                BookId = (await _walletRepository.GetDefaultAsync(rule.CustomerId))?.Id 
                    ?? throw new InvalidOperationException("No default book found"),
                WalletId = rule.WalletId,
                CategoryId = rule.CategoryId,
                Description = rule.Description,
                Amount = rule.Amount,
                TransactionType = rule.TransactionType,
                TransactionDate = rule.NextRunDate,
                IsRecurring = true,
                RecurringRuleId = rule.Id
            };

            await _transactionRepository.AddAsync(transaction);

            // Calculate next run date
            rule.NextRunDate = rule.NextRunDate.AddDays(rule.FrequencyDays);
            if (rule.EndDate.HasValue && rule.NextRunDate > rule.EndDate)
            {
                rule.IsActive = false;
            }
            await _ruleRepository.UpdateAsync(rule);

            generatedTransactions.Add(new BookTransactionDto
            {
                Id = transaction.Id,
                BookId = transaction.BookId,
                WalletId = transaction.WalletId,
                CategoryId = transaction.CategoryId,
                Description = transaction.Description,
                Amount = transaction.Amount,
                TransactionType = transaction.TransactionType,
                TransactionDate = transaction.TransactionDate,
                IsRecurring = transaction.IsRecurring,
                RecurringRuleId = transaction.RecurringRuleId
            });
        }

        return generatedTransactions;
    }

    private static RecurringRuleDto MapToDto(Domain.Entities.RecurringRule rule)
    {
        return new RecurringRuleDto
        {
            Id = rule.Id,
            CustomerId = rule.CustomerId,
            CategoryId = rule.CategoryId,
            WalletId = rule.WalletId,
            Description = rule.Description,
            Amount = rule.Amount,
            TransactionType = rule.TransactionType,
            FrequencyDays = rule.FrequencyDays,
            NextRunDate = rule.NextRunDate,
            EndDate = rule.EndDate,
            IsActive = rule.IsActive,
            CreatedAt = rule.CreatedAt
        };
    }
}
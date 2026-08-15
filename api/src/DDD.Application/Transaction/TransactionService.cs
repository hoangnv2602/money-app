using DDD.Application.Common;
using DDD.Application.Contracts.Transaction;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Transaction;

public class TransactionService : ITransactionService
{
    private readonly IBookTransactionRepository _transactionRepository;
    private readonly ResourceGuard _guard;

    public TransactionService(IBookTransactionRepository transactionRepository, ResourceGuard guard)
    {
        _transactionRepository = transactionRepository;
        _guard = guard;
    }

    public async Task<List<TransactionDto>> GetByBookIdAsync(Guid bookId)
    {
        await _guard.EnsureBookAsync(bookId);

        var transactions = await _transactionRepository.GetByBookIdAsync(bookId);
        return transactions.Select(MapToDto).ToList();
    }

    public async Task<List<TransactionDto>> GetByWalletIdAsync(Guid walletId)
    {
        await _guard.EnsureWalletAsync(walletId);

        var transactions = await _transactionRepository.GetByWalletIdAsync(walletId);
        return transactions.Select(MapToDto).ToList();
    }

    public async Task<List<TransactionDto>> GetByDateRangeAsync(Guid bookId, DateTime startDate, DateTime endDate)
    {
        await _guard.EnsureBookAsync(bookId);

        var transactions = await _transactionRepository.GetByDateRangeAsync(bookId, startDate, endDate);
        return transactions.Select(MapToDto).ToList();
    }

    public async Task<TransactionDto?> GetByIdAsync(Guid id)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id);
        if (transaction == null) return null;

        await _guard.EnsureBookAsync(transaction.BookId);
        return MapToDto(transaction);
    }

    public async Task<TransactionDto> CreateAsync(CreateTransactionRequest request)
    {
        await _guard.EnsureBookAsync(request.BookId);
        if (request.WalletId.HasValue)
            await _guard.EnsureWalletAsync(request.WalletId.Value);

        var transaction = new Domain.Entities.BookTransaction
        {
            BookId = request.BookId,
            WalletId = request.WalletId,
            CategoryId = request.CategoryId,
            Description = request.Description,
            Amount = request.Amount,
            TransactionType = request.TransactionType,
            TransactionDate = request.TransactionDate,
            Note = request.Note,
            Color = request.Color,
            IsRecurring = false
        };

        await _transactionRepository.AddAsync(transaction);
        return MapToDto(transaction);
    }

    public async Task<TransactionDto> UpdateAsync(Guid id, UpdateTransactionRequest request)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id);
        if (transaction == null) throw new InvalidOperationException("Transaction not found");

        await _guard.EnsureBookAsync(transaction.BookId);

        if (request.WalletId.HasValue)
        {
            await _guard.EnsureWalletAsync(request.WalletId.Value);
            transaction.WalletId = request.WalletId.Value;
        }
        if (request.CategoryId.HasValue) transaction.CategoryId = request.CategoryId.Value;
        if (request.Description != null) transaction.Description = request.Description;
        if (request.Amount.HasValue) transaction.Amount = request.Amount.Value;
        if (request.TransactionType.HasValue) transaction.TransactionType = request.TransactionType.Value;
        if (request.TransactionDate.HasValue) transaction.TransactionDate = request.TransactionDate.Value;
        if (request.Note != null) transaction.Note = request.Note;
        if (request.Color != null) transaction.Color = request.Color;

        await _transactionRepository.UpdateAsync(transaction);
        return MapToDto(transaction);
    }

    public async Task DeleteAsync(Guid id)
    {
        var transaction = await _transactionRepository.GetByIdAsync(id)
            ?? throw new InvalidOperationException("Transaction not found");

        await _guard.EnsureBookAsync(transaction.BookId);
        await _transactionRepository.DeleteAsync(id);
    }

    private static TransactionDto MapToDto(Domain.Entities.BookTransaction t)
    {
        return new TransactionDto
        {
            Id = t.Id,
            BookId = t.BookId,
            WalletId = t.WalletId,
            WalletName = t.Wallet?.Name,
            CategoryId = t.CategoryId,
            CategoryName = t.Category?.Name,
            CategoryIcon = t.Category?.Icon,
            CategoryColor = t.Category?.Color,
            Description = t.Description,
            Amount = t.Amount,
            TransactionType = t.TransactionType,
            TransactionTypeName = t.TransactionType switch
            {
                1 => "Thu nhập",
                2 => "Chi tiêu",
                3 => "Vay/Nợ",
                _ => "Khác"
            },
            TransactionDate = t.TransactionDate,
            Note = t.Note,
            Color = t.Color,
            IsRecurring = t.IsRecurring,
            CreatedAt = t.CreatedAt
        };
    }
}
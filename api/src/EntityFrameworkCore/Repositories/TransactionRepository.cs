using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using TransactionEntity = Api.Src.Domain.Entities.Transaction;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class TransactionRepository : ITransactionRepository
{
    private readonly AppDbContext _context;

    public TransactionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<TransactionEntity?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Transactions
            .Include(t => t.Book)
            .ThenInclude(b => b.Customer)
            .Include(t => t.Category)
            .FirstOrDefaultAsync(t => t.Id == id && !t.IsDeleted, ct);
    }

    public async Task<IEnumerable<TransactionEntity>> GetByBookIdAsync(int bookId, CancellationToken ct = default)
    {
        return await _context.Transactions
            .Where(t => t.BookId == bookId && !t.IsDeleted)
            .Include(t => t.Category)
            .OrderByDescending(t => t.TransactionDate)
            .ToListAsync(ct);
    }

    public async Task<(IEnumerable<TransactionEntity> Transactions, int Total)> GetAllAsync(
        int page, int pageSize, int? bookId, int? customerId, DateTime? fromDate, DateTime? toDate, string? search, CancellationToken ct = default)
    {
        var query = _context.Transactions
            .Include(t => t.Book)
            .ThenInclude(b => b.Customer)
            .Include(t => t.Category)
            .Where(t => !t.IsDeleted);

        if (bookId.HasValue)
            query = query.Where(t => t.BookId == bookId.Value);

        if (customerId.HasValue)
            query = query.Where(t => t.Book.CustomerId == customerId.Value);

        if (fromDate.HasValue)
            query = query.Where(t => t.TransactionDate >= fromDate.Value);

        if (toDate.HasValue)
            query = query.Where(t => t.TransactionDate <= toDate.Value);

        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(t => 
                (t.Description != null && t.Description.ToLower().Contains(searchLower)) ||
                (t.Note != null && t.Note.ToLower().Contains(searchLower)) ||
                t.Category.Name.ToLower().Contains(searchLower));
        }
        
        var total = await query.CountAsync(ct);
        
        var transactions = await query
            .OrderByDescending(t => t.TransactionDate)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        
        return (transactions, total);
    }

    public async Task<TransactionEntity> AddAsync(TransactionEntity transaction, CancellationToken ct = default)
    {
        var entry = await _context.Transactions.AddAsync(transaction, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(TransactionEntity transaction, CancellationToken ct = default)
    {
        _context.Transactions.Update(transaction);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var transaction = await _context.Transactions.FindAsync(new object[] { id }, ct);
        if (transaction != null)
        {
            transaction.IsDeleted = true;
            transaction.DeletionTime = DateTime.UtcNow;
        }
    }

    public async Task<decimal> GetTotalByBookIdAsync(int bookId, CancellationToken ct = default)
    {
        return await _context.Transactions
            .Where(t => t.BookId == bookId && !t.IsDeleted && t.TransactionType == "EXPENSE")
            .SumAsync(t => t.Amount, ct);
    }
}
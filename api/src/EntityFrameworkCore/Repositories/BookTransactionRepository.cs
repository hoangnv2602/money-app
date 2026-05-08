using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using BookTransactionEntity = Api.Src.Domain.Entities.BookTransaction;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class BookTransactionRepository : IBookTransactionRepository
{
    private readonly AppDbContext _context;

    public BookTransactionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<BookTransactionEntity?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.BookTransactions
            .Include(t => t.Book)
            .ThenInclude(b => b.Customer)
            .Include(t => t.Category)
            .FirstOrDefaultAsync(t => t.Id == id && !t.IsDeleted, ct);
    }

    public async Task<IEnumerable<BookTransactionEntity>> GetByBookIdAsync(int bookId, CancellationToken ct = default)
    {
        return await _context.BookTransactions
            .Where(t => t.BookId == bookId && !t.IsDeleted)
            .Include(t => t.Category)
            .OrderByDescending(t => t.TransactionDate)
            .ToListAsync(ct);
    }

    public async Task<(IEnumerable<BookTransactionEntity> Transactions, int Total)> GetAllAsync(
        int page, int pageSize, int? bookId, int? customerId, DateTime? fromDate, DateTime? toDate, string? search, CancellationToken ct = default)
    {
        var query = _context.BookTransactions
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

    public async Task<BookTransactionEntity> AddAsync(BookTransactionEntity transaction, CancellationToken ct = default)
    {
        var entry = await _context.BookTransactions.AddAsync(transaction, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(BookTransactionEntity transaction, CancellationToken ct = default)
    {
        _context.BookTransactions.Update(transaction);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var transaction = await _context.BookTransactions.FindAsync(new object[] { id }, ct);
        if (transaction != null)
        {
            transaction.IsDeleted = true;
            transaction.DeletionTime = DateTime.UtcNow;
        }
    }
}
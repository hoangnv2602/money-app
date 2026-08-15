using Microsoft.EntityFrameworkCore;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

public class BookTransactionRepository : IBookTransactionRepository
{
    private readonly AppDbContext _context;

    public BookTransactionRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<BookTransaction?> GetByIdAsync(Guid id)
    {
        return await _context.BookTransactions
            .Include(bt => bt.Book)
            .Include(bt => bt.Wallet)
            .Include(bt => bt.Category)
            .FirstOrDefaultAsync(bt => bt.Id == id);
    }

    public async Task<IEnumerable<BookTransaction>> GetByBookIdAsync(Guid bookId)
    {
        return await _context.BookTransactions
            .Where(bt => bt.BookId == bookId)
            .Include(bt => bt.Wallet)
            .Include(bt => bt.Category)
            .OrderByDescending(bt => bt.TransactionDate)
            .ToListAsync();
    }

    public async Task<IEnumerable<BookTransaction>> GetByWalletIdAsync(Guid walletId)
    {
        return await _context.BookTransactions
            .Where(bt => bt.WalletId == walletId)
            .Include(bt => bt.Book)
            .Include(bt => bt.Category)
            .OrderByDescending(bt => bt.TransactionDate)
            .ToListAsync();
    }

    public async Task<IEnumerable<BookTransaction>> GetByDateRangeAsync(Guid bookId, DateTime startDate, DateTime endDate)
    {
        return await _context.BookTransactions
            .Where(bt => bt.BookId == bookId && bt.TransactionDate >= startDate && bt.TransactionDate <= endDate)
            .Include(bt => bt.Wallet)
            .Include(bt => bt.Category)
            .OrderByDescending(bt => bt.TransactionDate)
            .ToListAsync();
    }

    public async Task<BookTransaction> AddAsync(BookTransaction transaction)
    {
        _context.BookTransactions.Add(transaction);
        await _context.SaveChangesAsync();
        return transaction;
    }

    public async Task UpdateAsync(BookTransaction transaction)
    {
        _context.BookTransactions.Update(transaction);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var transaction = await GetByIdAsync(id);
        if (transaction != null)
        {
            _context.BookTransactions.Remove(transaction);
            await _context.SaveChangesAsync();
        }
    }

    public async Task<decimal> GetBalanceByWalletIdAsync(Guid walletId)
    {
        var income = await _context.BookTransactions
            .Where(bt => bt.WalletId == walletId && bt.TransactionType == 1)
            .SumAsync(bt => bt.Amount);

        var expense = await _context.BookTransactions
            .Where(bt => bt.WalletId == walletId && bt.TransactionType == 2)
            .SumAsync(bt => bt.Amount);

        return income - expense;
    }
}
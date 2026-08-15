using Microsoft.EntityFrameworkCore;
using DDD.Domain.Entities;
using DDD.Domain.Interfaces.Repositories;
using DDD.EntityFrameworkCore;

namespace DDD.EntityFrameworkCore.Repositories;

public class BookRepository : IBookRepository
{
    private readonly AppDbContext _context;

    public BookRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Book?> GetByIdAsync(Guid id)
    {
        return await _context.Books
            .Include(b => b.Customer)
            .Include(b => b.Transactions)
            .Include(b => b.Budgets)
            .FirstOrDefaultAsync(b => b.Id == id);
    }

    public async Task<IEnumerable<Book>> GetByCustomerIdAsync(Guid customerId)
    {
        return await _context.Books
            .Where(b => b.CustomerId == customerId)
            .Include(b => b.Transactions)
            .Include(b => b.Budgets)
            .ToListAsync();
    }

    public async Task<Book?> GetDefaultAsync(Guid customerId)
    {
        return await _context.Books
            .FirstOrDefaultAsync(b => b.CustomerId == customerId && b.IsDefault);
    }

    public async Task<(IEnumerable<Book> items, int total)> GetAllAsync(int page = 1, int pageSize = 10, string? search = null)
    {
        var query = _context.Books
            .Include(b => b.Customer)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            query = query.Where(b => b.Name.Contains(search) || (b.Description != null && b.Description.Contains(search)));
        }

        var total = await query.CountAsync();
        var items = await query
            .OrderByDescending(b => b.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return (items, total);
    }

    public async Task<Book> AddAsync(Book book)
    {
        _context.Books.Add(book);
        await _context.SaveChangesAsync();
        return book;
    }

    public async Task UpdateAsync(Book book)
    {
        _context.Books.Update(book);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var book = await GetByIdAsync(id);
        if (book != null)
        {
            _context.Books.Remove(book);
            await _context.SaveChangesAsync();
        }
    }
}
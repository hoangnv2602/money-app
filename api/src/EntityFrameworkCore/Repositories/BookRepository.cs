using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using BookEntity = Api.Src.Domain.Entities.Book;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class BookRepository : IBookRepository
{
    private readonly AppDbContext _context;

    public BookRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<BookEntity?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Books
            .Include(b => b.Customer)
            .FirstOrDefaultAsync(b => b.Id == id, ct);
    }

    public async Task<IEnumerable<BookEntity>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default)
    {
        return await _context.Books
            .Where(b => b.CustomerId == customerId && !b.IsDeleted)
            .OrderByDescending(b => b.IsDefault)
            .ThenBy(b => b.Name)
            .ToListAsync(ct);
    }

    public async Task<(IEnumerable<BookEntity> Books, int Total)> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var query = _context.Books
            .Include(b => b.Customer)
            .Where(b => !b.IsDeleted);

        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(b => 
                b.Name.ToLower().Contains(searchLower) ||
                b.Customer.FullName.ToLower().Contains(searchLower));
        }
        
        var total = await query.CountAsync(ct);
        
        var books = await query
            .OrderByDescending(b => b.CreationTime)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        
        return (books, total);
    }

    public async Task<BookEntity> AddAsync(BookEntity book, CancellationToken ct = default)
    {
        var entry = await _context.Books.AddAsync(book, ct);
        return entry.Entity;
    }

    public Task UpdateAsync(BookEntity book, CancellationToken ct = default)
    {
        _context.Books.Update(book);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var book = await _context.Books.FindAsync(new object[] { id }, ct);
        if (book != null)
        {
            book.IsDeleted = true;
            book.DeletionTime = DateTime.UtcNow;
        }
    }
}
using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace Api.Src.EntityFrameworkCore.Repositories;

public class CustomerRepository : ICustomerRepository
{
    private readonly AppDbContext _context;

    public CustomerRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<Customer?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        return await _context.Customers.FindAsync(new object[] { id }, ct);
    }

    public async Task<Customer?> GetByEmailAsync(string email, CancellationToken ct = default)
    {
        return await _context.Customers
            .FirstOrDefaultAsync(c => c.Email.ToLower() == email.ToLower() && !c.IsDeleted, ct);
    }

    public async Task<Customer?> GetByPhoneNumberAsync(string phoneNumber, CancellationToken ct = default)
    {
        return await _context.Customers
            .FirstOrDefaultAsync(c => c.PhoneNumber == phoneNumber && !c.IsDeleted, ct);
    }

    public async Task<Customer?> GetByEmailVerificationTokenAsync(string token, CancellationToken ct = default)
    {
        return await _context.Customers
            .FirstOrDefaultAsync(c => c.EmailVerificationToken == token 
                && c.EmailVerificationTokenExpiry > DateTime.UtcNow 
                && !c.IsDeleted, ct);
    }

    public async Task<(IEnumerable<Customer> Customers, int Total)> GetAllAsync(
        int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var query = _context.Customers.Where(c => !c.IsDeleted);
        
        if (!string.IsNullOrWhiteSpace(search))
        {
            var searchLower = search.ToLower();
            query = query.Where(c => 
                c.FullName.ToLower().Contains(searchLower) || 
                c.Email.ToLower().Contains(searchLower) ||
                (c.PhoneNumber != null && c.PhoneNumber.Contains(search)));
        }
        
        var total = await query.CountAsync(ct);
        
        var customers = await query
            .OrderByDescending(c => c.CreationTime)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        
        return (customers, total);
    }

    public async Task<Customer> AddAsync(Customer customer, CancellationToken ct = default)
    {
        var entry = await _context.Customers.AddAsync(customer, ct);
        await _context.SaveChangesAsync(ct);
        return entry.Entity;
    }

    public Task UpdateAsync(Customer customer, CancellationToken ct = default)
    {
        _context.Customers.Update(customer);
        return Task.CompletedTask;
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        var customer = new Customer { Id = id };
        _context.Customers.Remove(customer);
    }

    public async Task<bool> EmailExistsAsync(string email, CancellationToken ct = default)
    {
        return await _context.Customers
            .AnyAsync(c => c.Email.ToLower() == email.ToLower() && !c.IsDeleted, ct);
    }

    public async Task<bool> PhoneExistsAsync(string phoneNumber, CancellationToken ct = default)
    {
        return await _context.Customers
            .AnyAsync(c => c.PhoneNumber == phoneNumber && !c.IsDeleted, ct);
    }

    public async Task UpdateFcmTokenAsync(int customerId, string fcmToken, CancellationToken ct = default)
    {
        var customer = await _context.Customers.FindAsync(new object[] { customerId }, ct);
        if (customer != null)
        {
            customer.FcmToken = fcmToken;
            customer.FcmTokenUpdatedAt = DateTime.UtcNow;
        }
    }
}
using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Contracts.Abstractions.Infrastructure;
using DDD.Application.Contracts.Customer;

namespace DDD.Application.Customer;

public class CustomerService : ICustomerService
{
    private readonly ICustomerRepository _customerRepository;
    private readonly IWalletRepository _walletRepository;
    private readonly IBookRepository _bookRepository;
    private readonly IPasswordHasher _passwordHasher;

    public CustomerService(
        ICustomerRepository customerRepository,
        IWalletRepository walletRepository,
        IBookRepository bookRepository,
        IPasswordHasher passwordHasher)
    {
        _customerRepository = customerRepository;
        _walletRepository = walletRepository;
        _bookRepository = bookRepository;
        _passwordHasher = passwordHasher;
    }

    public async Task<CustomerDto?> GetByIdAsync(Guid id)
    {
        var customer = await _customerRepository.GetByIdAsync(id);
        return customer == null ? null : MapToDto(customer);
    }

    public async Task<List<CustomerDto>> GetAllAsync(int page = 1, int pageSize = 10)
    {
        var customers = await _customerRepository.GetAllAsync(page, pageSize);
        return customers.Select(MapToDto).ToList();
    }

    public async Task<int> GetTotalCountAsync()
    {
        return await _customerRepository.GetTotalCountAsync();
    }

    public async Task<CustomerDto> CreateAsync(CreateCustomerRequest request)
    {
        // Check if email already exists
        var existing = await _customerRepository.GetByEmailAsync(request.Email);
        if (existing != null)
            throw new InvalidOperationException("Email already registered");

        var customer = new Domain.Entities.Customer
        {
            Email = request.Email,
            PasswordHash = _passwordHasher.Hash(request.Password),
            FullName = request.FullName,
            PhoneNumber = request.PhoneNumber,
            IsActive = true
        };

        await _customerRepository.AddAsync(customer);
        return MapToDto(customer);
    }

    public async Task<CustomerDto> UpdateAsync(Guid id, UpdateCustomerRequest request)
    {
        var customer = await _customerRepository.GetByIdAsync(id);
        if (customer == null) throw new InvalidOperationException("Customer not found");

        if (request.FullName != null) customer.FullName = request.FullName;
        if (request.PhoneNumber != null) customer.PhoneNumber = request.PhoneNumber;
        if (request.AvatarUrl != null) customer.AvatarUrl = request.AvatarUrl;
        if (request.Address != null) customer.Address = request.Address;
        if (request.DateOfBirth.HasValue) customer.DateOfBirth = request.DateOfBirth;

        await _customerRepository.UpdateAsync(customer);
        return MapToDto(customer);
    }

    public async Task DeleteAsync(Guid id)
    {
        await _customerRepository.DeleteAsync(id);
    }

    private static CustomerDto MapToDto(Domain.Entities.Customer customer)
    {
        return new CustomerDto
        {
            Id = customer.Id,
            Email = customer.Email,
            FullName = customer.FullName,
            PhoneNumber = customer.PhoneNumber,
            AvatarUrl = customer.AvatarUrl,
            Address = customer.Address,
            DateOfBirth = customer.DateOfBirth,
            LastLoginAt = customer.LastLoginAt,
            IsActive = customer.IsActive,
            EmailVerified = customer.EmailVerified,
            CreatedAt = customer.CreatedAt
        };
    }
}
using Api.Src.Application.Customer.DTOs;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Infrastructure.Services;
using Api.Shared.Application.Common;

namespace Api.Src.Application.Customer.Services;

public interface ICustomerService
{
    Task<Result<CustomerDto>> CreateAsync(CreateCustomerRequest request, CancellationToken ct = default);
    Task<Result<CustomerDto>> UpdateAsync(int id, UpdateCustomerRequest request, CancellationToken ct = default);
    Task<Result<CustomerPagedResult>> GetAllAsync(int page, int pageSize, string? search, CancellationToken ct = default);
    Task<Result<CustomerDto>> GetByIdAsync(int id, CancellationToken ct = default);
    Task<Result> DeleteAsync(int id, CancellationToken ct = default);
    Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default);
    Task<Result> UpdateFcmTokenAsync(int id, string fcmToken, CancellationToken ct = default);
}

public class CustomerService : ICustomerService
{
    private readonly ICustomerRepository _customerRepository;
    private readonly IPasswordHasher _passwordHasher;

    public CustomerService(
        ICustomerRepository customerRepository,
        IPasswordHasher passwordHasher)
    {
        _customerRepository = customerRepository;
        _passwordHasher = passwordHasher;
    }

    public async Task<Result<CustomerDto>> CreateAsync(CreateCustomerRequest request, CancellationToken ct = default)
    {
        // Check if email already exists
        if (await _customerRepository.EmailExistsAsync(request.Email, ct))
        {
            return Result<CustomerDto>.Failure("Email đã được sử dụng", "DUPLICATE_EMAIL");
        }

        // Check phone if provided
        if (!string.IsNullOrEmpty(request.PhoneNumber))
        {
            if (await _customerRepository.PhoneExistsAsync(request.PhoneNumber, ct))
            {
                return Result<CustomerDto>.Failure("Số điện thoại đã được sử dụng", "DUPLICATE_PHONE");
            }
        }

        var customer = new Api.Src.Domain.Entities.Customer
        {
            Email = request.Email.ToLower().Trim(),
            PasswordHash = _passwordHasher.HashPassword(request.Password),
            FullName = request.FullName.Trim(),
            PhoneNumber = request.PhoneNumber?.Trim(),
            IsEmailVerified = false,
            IsPhoneVerified = false,
            IsActive = true,
            IsKycVerified = false,
            EmailVerificationToken = Guid.NewGuid().ToString("N"),
            EmailVerificationTokenExpiry = DateTime.UtcNow.AddHours(24),
            CreationTime = DateTime.UtcNow
        };

        await _customerRepository.AddAsync(customer, ct);

        return Result<CustomerDto>.Success(MapToDto(customer));
    }

    public async Task<Result<CustomerDto>> UpdateAsync(int id, UpdateCustomerRequest request, CancellationToken ct = default)
    {
        var customer = await _customerRepository.GetByIdAsync(id, ct);
        if (customer == null)
        {
            return Result<CustomerDto>.Failure("Customer không tìm thấy", "NOT_FOUND");
        }

        if (request.FullName != null)
            customer.FullName = request.FullName.Trim();
        if (request.PhoneNumber != null)
            customer.PhoneNumber = request.PhoneNumber.Trim();
        if (request.IsActive.HasValue)
            customer.IsActive = request.IsActive.Value;

        await _customerRepository.UpdateAsync(customer, ct);

        return Result<CustomerDto>.Success(MapToDto(customer));
    }

    public async Task<Result<CustomerPagedResult>> GetAllAsync(
        int page, int pageSize, string? search, CancellationToken ct = default)
    {
        var (customers, total) = await _customerRepository.GetAllAsync(page, pageSize, search, ct);

        var customerDtos = customers.Select(MapToListDto);

        return Result<CustomerPagedResult>.Success(new CustomerPagedResult
        {
            Customers = customerDtos,
            Total = total,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Result<CustomerDto>> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var customer = await _customerRepository.GetByIdAsync(id, ct);
        if (customer == null)
        {
            return Result<CustomerDto>.Failure("Customer không tìm thấy", "NOT_FOUND");
        }

        return Result<CustomerDto>.Success(MapToDto(customer));
    }

    public async Task<Result> DeleteAsync(int id, CancellationToken ct = default)
    {
        var customer = await _customerRepository.GetByIdAsync(id, ct);
        if (customer == null)
        {
            return Result.Failure("Customer không tìm thấy", "NOT_FOUND");
        }

        await _customerRepository.DeleteAsync(id, ct);
        return Result.Success();
    }

    public async Task<Result> SetActiveAsync(int id, bool isActive, CancellationToken ct = default)
    {
        var customer = await _customerRepository.GetByIdAsync(id, ct);
        if (customer == null)
        {
            return Result.Failure("Customer không tìm thấy", "NOT_FOUND");
        }

        customer.IsActive = isActive;
        await _customerRepository.UpdateAsync(customer, ct);

        return Result.Success();
    }

    public async Task<Result> UpdateFcmTokenAsync(int id, string fcmToken, CancellationToken ct = default)
    {
        await _customerRepository.UpdateFcmTokenAsync(id, fcmToken, ct);
        return Result.Success();
    }

    private static CustomerDto MapToDto(Api.Src.Domain.Entities.Customer customer)
    {
        return new CustomerDto
        {
            Id = customer.Id,
            Email = customer.Email,
            FullName = customer.FullName,
            AvatarUrl = customer.AvatarUrl,
            PhoneNumber = customer.PhoneNumber,
            IsEmailVerified = customer.IsEmailVerified,
            IsPhoneVerified = customer.IsPhoneVerified,
            IsActive = customer.IsActive,
            IsKycVerified = customer.IsKycVerified,
            FcmToken = customer.FcmToken,
            FcmTokenUpdatedAt = customer.FcmTokenUpdatedAt,
            DateOfBirth = customer.DateOfBirth,
            NationalId = customer.NationalId,
            CreationTime = customer.CreationTime
        };
    }

    private static CustomerListDto MapToListDto(Api.Src.Domain.Entities.Customer customer)
    {
        return new CustomerListDto
        {
            Id = customer.Id,
            Email = customer.Email,
            FullName = customer.FullName,
            AvatarUrl = customer.AvatarUrl,
            PhoneNumber = customer.PhoneNumber,
            IsEmailVerified = customer.IsEmailVerified,
            IsPhoneVerified = customer.IsPhoneVerified,
            IsActive = customer.IsActive,
            IsKycVerified = customer.IsKycVerified,
            CreationTime = customer.CreationTime
        };
    }
}
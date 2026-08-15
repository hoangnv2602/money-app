using System.Security.Claims;

namespace DDD.Application.Contracts.Abstractions.Infrastructure;

public interface IJwtService
{
    string GenerateToken(Guid userId, string email, string role, Guid? customerId = null);
    ClaimsPrincipal? ValidateToken(string token);
}

using System.Security.Claims;

namespace DDD.Application.Contracts.Abstractions.Infrastructure;

public interface IJwtService
{
    string GenerateToken(int userId, string email, string role, int? customerId = null);
    ClaimsPrincipal? ValidateToken(string token);
}
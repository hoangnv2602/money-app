using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Domain.Entities;

namespace Api.Src.Domain.Interfaces.Repositories;

public interface IRefreshTokenRepository
{
    Task<RefreshToken?> GetByTokenAsync(string token, CancellationToken ct = default);
    Task<IEnumerable<RefreshToken>> GetByAdminIdAsync(int adminId, CancellationToken ct = default);
    Task<IEnumerable<RefreshToken>> GetByCustomerIdAsync(int customerId, CancellationToken ct = default);
    Task<RefreshToken> AddAsync(RefreshToken refreshToken, CancellationToken ct = default);
    Task RevokeAsync(string token, string? ip, CancellationToken ct = default);
    Task RevokeAllByAdminIdAsync(int adminId, string? ip, CancellationToken ct = default);
    Task RevokeAllByCustomerIdAsync(int customerId, string? ip, CancellationToken ct = default);
}
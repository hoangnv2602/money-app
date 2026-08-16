using DDD.Domain.Entities;

namespace DDD.Domain.Interfaces.Repositories;

public interface IRefreshTokenRepository
{
    Task<RefreshToken?> GetByIdAsync(Guid id);
    /// <summary>Tra theo hash, vì DB không giữ chuỗi token gốc.</summary>
    Task<RefreshToken?> GetByTokenHashAsync(string tokenHash);
    Task<IEnumerable<RefreshToken>> GetByCustomerIdAsync(Guid customerId);
    Task<RefreshToken> AddAsync(RefreshToken refreshToken);
    Task UpdateAsync(RefreshToken refreshToken);
    Task DeleteAsync(Guid id);
    Task DeleteByCustomerIdAsync(Guid customerId);
}
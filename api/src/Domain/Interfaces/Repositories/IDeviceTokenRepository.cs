using System.Collections.Generic;
using System.Threading.Tasks;
using Api.Src.Domain.Entities;
using Api.Shared.Domain.Interfaces.Repositories;

namespace Api.Src.Domain.Interfaces.Repositories
{
    public interface IDeviceTokenRepository : IRepository<DeviceToken>
    {
        Task<DeviceToken?> GetByTokenAsync(string token);
        Task<DeviceToken?> GetByUserIdAndTokenAsync(int userId, string token);
        Task<List<DeviceToken>> GetActiveTokensByUserIdAsync(int userId);
        Task<int> DeactivateTokenAsync(int userId, string token);
        Task<int> DeactivateAllUserTokensAsync(int userId);
        Task<int> DeactivateOtherDevicesAsync(int userId, string excludeToken);
        Task<bool> IsTokenExistsAsync(int userId, string token);
    }
}

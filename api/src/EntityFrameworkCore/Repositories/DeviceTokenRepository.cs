using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.EntityFrameworkCore;
using Api.Shared.EntityFrameworkCore.Repositories;

namespace Api.Src.EntityFrameworkCore.Repositories
{
    public class DeviceTokenRepository : EfCoreRepository<DeviceToken>, IDeviceTokenRepository
    {
        public DeviceTokenRepository(AppDbContext context) : base(context)
        {
        }

        public async Task<DeviceToken?> GetByTokenAsync(string token)
        {
            return await _dbSet
                .FirstOrDefaultAsync(t => t.Token == token && t.IsActive);
        }

        public async Task<DeviceToken?> GetByUserIdAndTokenAsync(int userId, string token)
        {
            return await _dbSet
                .FirstOrDefaultAsync(t => t.UserId == userId && t.Token == token);
        }

        public async Task<List<DeviceToken>> GetActiveTokensByUserIdAsync(int userId)
        {
            return await _dbSet
                .Where(t => t.UserId == userId && t.IsActive)
                .ToListAsync();
        }

        public async Task<int> DeactivateTokenAsync(int userId, string token)
        {
            var deviceToken = await GetByUserIdAndTokenAsync(userId, token);
            if (deviceToken != null)
            {
                deviceToken.IsActive = false;
                _dbSet.Update(deviceToken);
                return 1;
            }
            return 0;
        }

        public async Task<int> DeactivateAllUserTokensAsync(int userId)
        {
            var tokens = await _dbSet
                .Where(t => t.UserId == userId && t.IsActive)
                .ToListAsync();
            
            foreach (var token in tokens)
            {
                token.IsActive = false;
            }
            
            _dbSet.UpdateRange(tokens);
            return tokens.Count;
        }

        public async Task<int> DeactivateOtherDevicesAsync(int userId, string excludeToken)
        {
            var tokens = await _dbSet
                .Where(t => t.UserId == userId && t.Token != excludeToken && t.IsActive)
                .ToListAsync();
            
            foreach (var token in tokens)
            {
                token.IsActive = false;
            }
            
            _dbSet.UpdateRange(tokens);
            return tokens.Count;
        }

        public async Task<bool> IsTokenExistsAsync(int userId, string token)
        {
            return await _dbSet
                .AnyAsync(t => t.UserId == userId && t.Token == token && t.IsActive);
        }
    }
}

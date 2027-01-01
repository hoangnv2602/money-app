using DDD.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DDD.Assistant;

public class AiUsageRepository : IAiUsageRepository
{
    private readonly AppDbContext _context;

    public AiUsageRepository(AppDbContext context)
    {
        _context = context;
    }

    public Task<int> GetAsync(Guid customerId, DateOnly day, AiFeature feature) =>
        _context.AiUsages
            .Where(u => u.CustomerId == customerId && u.Day == day && u.Feature == feature)
            .Select(u => u.Count)
            .FirstOrDefaultAsync();

    public async Task<bool> TryTakeAsync(Guid customerId, DateOnly day, AiFeature feature, int limit)
    {
        if (limit <= 0) return false;

        // Đếm và chặn trong cùng một câu lệnh: đọc rồi mới ghi thì bấm nhanh hai lần là vượt hạn mức.
        var kind = (int)feature;
        return await _context.Database.ExecuteSqlAsync($"""
            INSERT INTO "AiUsages" ("CustomerId", "Day", "Feature", "Count") VALUES ({customerId}, {day}, {kind}, 1)
            ON CONFLICT ("CustomerId", "Day", "Feature")
            DO UPDATE SET "Count" = "AiUsages"."Count" + 1 WHERE "AiUsages"."Count" < {limit}
            """) > 0;
    }
}

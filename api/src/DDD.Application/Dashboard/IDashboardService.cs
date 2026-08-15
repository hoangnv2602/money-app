using DDD.Application.Contracts.Dashboard;

namespace DDD.Application.Dashboard;

public interface IDashboardService
{
    Task<DashboardStatsDto> GetStatsAsync();
}

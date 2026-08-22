namespace DDD.Dashboard;

public interface IDashboardService
{
    Task<DashboardStatsDto> GetStatsAsync();
}

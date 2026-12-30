using DDD.Authorization;
using DDD.Permissions;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Dashboard;

[ApiController]
[Route("api/dashboard")]
public class DashboardController : ControllerBase
{
    private readonly IDashboardService _dashboardService;

    public DashboardController(IDashboardService dashboardService)
    {
        _dashboardService = dashboardService;
    }

    /// <summary>Số liệu tổng quan cho trang chủ web-admin.</summary>
    [HttpGet("stats")]

    [RequirePermission(PermissionDefinitions.Dashboard.View)]
    public async Task<ActionResult<DashboardStatsDto>> GetStats()
    {
        return Ok(await _dashboardService.GetStatsAsync());
    }
}

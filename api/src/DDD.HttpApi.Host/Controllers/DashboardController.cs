using DDD.Application.Contracts.Dashboard;
using DDD.Application.Dashboard;
using Microsoft.AspNetCore.Mvc;

namespace DDD.HttpApi.Host.Controllers;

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
    public async Task<ActionResult<DashboardStatsDto>> GetStats()
    {
        return Ok(await _dashboardService.GetStatsAsync());
    }
}

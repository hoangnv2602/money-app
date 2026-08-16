using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Contracts.Goal;
using DDD.Application.Goal;

namespace DDD.HttpApi.Host.Controllers;

/// <summary>
/// Mục tiêu tiết kiệm — dữ liệu riêng của từng khách hàng, quyền sở hữu do ResourceGuard
/// trong service kiểm nên không endpoint nào nhận customerId từ client.
/// </summary>
[ApiController]
[Route("api/goals")]
[Authorize]
public class GoalController : ControllerBase
{
    private readonly IGoalService _goalService;

    public GoalController(IGoalService goalService)
    {
        _goalService = goalService;
    }

    [HttpGet]
    public async Task<ActionResult<List<GoalDto>>> GetMine()
    {
        return Ok(await _goalService.GetMineAsync());
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<GoalDto>> GetById(Guid id)
    {
        var goal = await _goalService.GetByIdAsync(id);
        if (goal == null) return NotFound();
        return Ok(goal);
    }

    [HttpPost]
    public async Task<ActionResult<GoalDto>> Create([FromBody] CreateGoalRequest request)
    {
        var goal = await _goalService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = goal.Id }, goal);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<GoalDto>> Update(Guid id, [FromBody] UpdateGoalRequest request)
    {
        return Ok(await _goalService.UpdateAsync(id, request));
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _goalService.DeleteAsync(id);
        return NoContent();
    }
}

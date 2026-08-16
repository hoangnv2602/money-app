using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Contracts.Reminder;
using DDD.Application.Reminder;

namespace DDD.HttpApi.Host.Controllers;

/// <summary>
/// Nhắc nhở — dữ liệu riêng của từng khách hàng, quyền sở hữu do ResourceGuard trong
/// service kiểm nên không endpoint nào nhận customerId từ client.
/// </summary>
[ApiController]
[Route("api/reminders")]
[Authorize]
public class ReminderController : ControllerBase
{
    private readonly IReminderService _reminderService;

    public ReminderController(IReminderService reminderService)
    {
        _reminderService = reminderService;
    }

    /// <param name="includeDone">false = chỉ lấy việc chưa xử lý.</param>
    [HttpGet]
    public async Task<ActionResult<List<ReminderDto>>> GetMine([FromQuery] bool includeDone = true)
    {
        return Ok(await _reminderService.GetMineAsync(includeDone));
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<ReminderDto>> GetById(Guid id)
    {
        var reminder = await _reminderService.GetByIdAsync(id);
        if (reminder == null) return NotFound();
        return Ok(reminder);
    }

    [HttpPost]
    public async Task<ActionResult<ReminderDto>> Create([FromBody] CreateReminderRequest request)
    {
        var reminder = await _reminderService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = reminder.Id }, reminder);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<ReminderDto>> Update(Guid id, [FromBody] UpdateReminderRequest request)
    {
        return Ok(await _reminderService.UpdateAsync(id, request));
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _reminderService.DeleteAsync(id);
        return NoContent();
    }
}

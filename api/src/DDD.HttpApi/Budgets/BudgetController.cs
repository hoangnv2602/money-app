using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Budgets;

/// <summary>
/// Budgets — hạn mức chi tiêu của chính người dùng đang đăng nhập.
/// Ngân sách thuộc về người dùng chứ không thuộc ví, nên không có route theo ví;
/// muốn xem ngân sách chi phối một ví thì truyền <c>walletId</c> làm bộ lọc.
/// </summary>
[ApiController]
[Route("api/budgets")]
[Authorize]
public class BudgetController : ControllerBase
{
    private readonly IBudgetService _budgetService;

    public BudgetController(IBudgetService budgetService)
    {
        _budgetService = budgetService;
    }

    /// <summary>Ngân sách của tôi. Có date thì lọc theo ngân sách chứa ngày đó; thêm walletId để lọc theo ví.</summary>
    [HttpGet]
    public async Task<ActionResult<List<BudgetDto>>> GetMine(
        [FromQuery] DateTime? date,
        [FromQuery] Guid? walletId)
    {
        var budgets = date.HasValue
            ? await _budgetService.GetForDateAsync(date.Value, walletId)
            : await _budgetService.GetMineAsync();

        return Ok(budgets);
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<BudgetDto>> GetById(Guid id)
    {
        var budget = await _budgetService.GetByIdAsync(id);
        if (budget == null) return NotFound();
        return Ok(budget);
    }

    [HttpPost]
    public async Task<ActionResult<BudgetDto>> Create([FromBody] CreateBudgetRequest request)
    {
        var budget = await _budgetService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = budget.Id }, budget);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<BudgetDto>> Update(Guid id, [FromBody] UpdateBudgetRequest request)
    {
        var budget = await _budgetService.UpdateAsync(id, request);
        return Ok(budget);
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _budgetService.DeleteAsync(id);
        return NoContent();
    }
}

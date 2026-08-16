using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Budget;
using DDD.Application.Contracts.Budget;

namespace DDD.HttpApi.Host.Controllers;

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

    /// <summary>Ngân sách của tôi. Có month+year thì lọc theo tháng; thêm walletId để lọc theo ví.</summary>
    [HttpGet]
    public async Task<ActionResult<List<BudgetDto>>> GetMine(
        [FromQuery] int? month,
        [FromQuery] int? year,
        [FromQuery] Guid? walletId)
    {
        var budgets = month.HasValue && year.HasValue
            ? await _budgetService.GetByMonthYearAsync(month.Value, year.Value, walletId)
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

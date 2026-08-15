using Microsoft.AspNetCore.Mvc;
using DDD.Application.Budget;
using DDD.Application.Contracts.Budget;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/budgets")]
public class BudgetController : ControllerBase
{
    private readonly IBudgetService _budgetService;

    public BudgetController(IBudgetService budgetService)
    {
        _budgetService = budgetService;
    }

    [HttpGet("book/{bookId}")]
    public async Task<ActionResult<List<BudgetDto>>> GetByBookId(
        Guid bookId,
        [FromQuery] int? month,
        [FromQuery] int? year)
    {
        List<BudgetDto> budgets;
        if (month.HasValue && year.HasValue)
        {
            budgets = await _budgetService.GetByMonthYearAsync(bookId, month.Value, year.Value);
        }
        else
        {
            budgets = await _budgetService.GetByBookIdAsync(bookId);
        }
        return Ok(budgets);
    }

    [HttpGet("{id}")]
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

    [HttpPut("{id}")]
    public async Task<ActionResult<BudgetDto>> Update(Guid id, [FromBody] UpdateBudgetRequest request)
    {
        try
        {
            var budget = await _budgetService.UpdateAsync(id, request);
            return Ok(budget);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _budgetService.DeleteAsync(id);
        return NoContent();
    }
}
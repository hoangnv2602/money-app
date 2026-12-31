using DDD.Common;
using DDD.HttpApi;
using DDD.Transactions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.RecurringRules;

/// <summary>
/// Quy tắc sinh giao dịch định kỳ (tiền nhà, lương, phí thuê bao...) — dữ liệu riêng của
/// từng khách hàng. Quyền sở hữu do <c>ResourceGuard</c> trong service kiểm, nên các
/// endpoint ở đây không nhận customerId từ client mà lấy từ token.
/// </summary>
[ApiController]
[Route("api/recurring-transactions")]
[Authorize]
public class RecurringRuleController : BaseApiController
{
    private readonly IRecurringRuleService _recurringRuleService;

    public RecurringRuleController(IRecurringRuleService recurringRuleService)
    {
        _recurringRuleService = recurringRuleService;
    }

    /// <summary>Quy tắc định kỳ của chính người đang đăng nhập.</summary>
    [HttpGet]
    public async Task<ActionResult<List<RecurringRuleDto>>> GetMine()
    {
        return Ok(await _recurringRuleService.GetByCustomerIdAsync(CurrentCustomerId));
    }

    /// <summary>Hoá đơn của mình, chia nhóm theo hạn trả kèm tổng từng nhóm.</summary>
    [HttpGet("bills")]
    public async Task<ActionResult<List<BillGroupDto>>> GetMyBills() =>
        Ok(await _recurringRuleService.GetMyBillsAsync());

    /// <summary>Quy tắc của một khách hàng bất kỳ — dành cho web admin.</summary>
    [HttpGet("customer/{customerId:guid}")]
    public async Task<ActionResult<List<RecurringRuleDto>>> GetByCustomerId(Guid customerId)
    {
        return Ok(await _recurringRuleService.GetByCustomerIdAsync(customerId));
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<RecurringRuleDto>> GetById(Guid id)
    {
        var rule = await _recurringRuleService.GetByIdAsync(id);
        if (rule == null) return NotFound();
        return Ok(rule);
    }

    [HttpPost]
    public async Task<ActionResult<RecurringRuleDto>> Create([FromBody] CreateRecurringRuleRequest request)
    {
        var rule = await _recurringRuleService.CreateAsync(CurrentCustomerId, request);
        return CreatedAtAction(nameof(GetById), new { id = rule.Id }, rule);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<RecurringRuleDto>> Update(
        Guid id, [FromBody] UpdateRecurringRuleRequest request)
    {
        return Ok(await _recurringRuleService.UpdateAsync(id, request));
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _recurringRuleService.DeleteAsync(id);
        return NoContent();
    }

    /// <summary>
    /// Sinh giao dịch cho mọi quy tắc đã đến hạn. Dành cho scheduler chạy bằng tài khoản
    /// admin; gọi lại nhiều lần vẫn an toàn nhờ khoá chống trùng theo (quy tắc, mốc thời gian).
    /// </summary>
    [HttpPost("process-due")]
    public async Task<ActionResult<List<TransactionDto>>> ProcessDue()
    {
        return Ok(await _recurringRuleService.ProcessDueRulesAsync());
    }
}

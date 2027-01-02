using DDD.Authorization;
using DDD.Common;
using DDD.Permissions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Currencies;

/// <summary>
/// Danh sách đơn vị tiền tệ app cho phép chọn khi tạo ví — client dùng để dựng bảng
/// chọn thay vì hardcode, xem "Không truyền Map" ở money_app/CLAUDE.md. Danh sách đầy đủ
/// (kể cả đơn vị đã tắt) và các thao tác tạo/sửa/xoá chỉ dành cho admin.
/// </summary>
[ApiController]
[Route("api/currencies")]
[Authorize]
public class CurrencyController : ControllerBase
{
    private readonly ICurrencyService _currencyService;

    public CurrencyController(ICurrencyService currencyService)
    {
        _currencyService = currencyService;
    }

    [HttpGet]
    [AllowAnyAdmin]
    public async Task<ActionResult<List<CurrencyDto>>> GetAll()
    {
        return Ok(await _currencyService.GetActiveAsync());
    }

    [HttpGet("admin")]
    [RequirePermission(PermissionDefinitions.Currencies.View)]
    public async Task<ActionResult<PagedResult<CurrencyDto>>> GetAllForAdmin(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10,
        [FromQuery] string? search = null)
    {
        return Ok(await _currencyService.GetAllPagedAsync(page, pageSize, search));
    }

    [HttpGet("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Currencies.View)]
    public async Task<ActionResult<CurrencyDto>> GetById(Guid id)
    {
        var currency = await _currencyService.GetByIdAsync(id);
        if (currency == null) return NotFound();
        return Ok(currency);
    }

    [HttpPost]
    [RequirePermission(PermissionDefinitions.Currencies.Create)]
    public async Task<ActionResult<CurrencyDto>> Create([FromBody] CreateCurrencyRequest request)
    {
        var currency = await _currencyService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = currency.Id }, currency);
    }

    [HttpPut("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Currencies.Update)]
    public async Task<ActionResult<CurrencyDto>> Update(Guid id, [FromBody] UpdateCurrencyRequest request)
    {
        return Ok(await _currencyService.UpdateAsync(id, request));
    }

    [HttpDelete("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Currencies.Delete)]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _currencyService.DeleteAsync(id);
        return NoContent();
    }
}

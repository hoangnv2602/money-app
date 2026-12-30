using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.ExchangeRates;

/// <summary>
/// Tỉ giá quy đổi — chỉ để app gợi ý số tiền lúc nhập liệu (VD: nhập 100 USD khi ví
/// đang là VND thì điền sẵn số VND tương ứng). Không dùng để tính lại số dư hay tổng
/// đã lưu; xem "Ba quy tắc về tiền" ở CLAUDE.md.
/// </summary>
[ApiController]
[Route("api/exchange-rates")]
[Authorize]
public class ExchangeRateController : ControllerBase
{
    private readonly IExchangeRateService _exchangeRateService;

    public ExchangeRateController(IExchangeRateService exchangeRateService)
    {
        _exchangeRateService = exchangeRateService;
    }

    [HttpGet]
    public async Task<ActionResult<ExchangeRateDto>> GetRate([FromQuery] string from, [FromQuery] string to)
    {
        return Ok(await _exchangeRateService.GetRateAsync(from, to));
    }
}

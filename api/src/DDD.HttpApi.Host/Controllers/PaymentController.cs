using Microsoft.AspNetCore.Mvc;
using DDD.Application.Payment;
using DDD.Application.Contracts.Payment;

namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/payments")]
public class PaymentController : ControllerBase
{
    private readonly PaymentService _paymentService;

    public PaymentController(PaymentService paymentService)
    {
        _paymentService = paymentService;
    }

    [HttpPost("create-intent")]
    public async Task<ActionResult<PaymentIntentDto>> CreatePaymentIntent([FromBody] CreatePaymentIntentRequest request)
    {
        var intent = await _paymentService.CreatePaymentIntentAsync(request);
        return Ok(intent);
    }
}
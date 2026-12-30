using Microsoft.AspNetCore.Mvc;

namespace DDD.Payments;

[ApiController]
[Route("api/payments")]
public class PaymentController : ControllerBase
{
    private readonly IPaymentService _paymentService;

    public PaymentController(IPaymentService paymentService)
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

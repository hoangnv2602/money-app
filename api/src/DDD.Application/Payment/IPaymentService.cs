using DDD.Application.Contracts.Payment;

namespace DDD.Application.Payment;

public interface IPaymentService
{
    Task<PaymentIntentDto> CreatePaymentIntentAsync(CreatePaymentIntentRequest request);
}

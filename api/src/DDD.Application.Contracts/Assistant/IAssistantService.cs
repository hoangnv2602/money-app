namespace DDD.Assistant;

public interface IAssistantService
{
    Task<AssistantStatusDto> GetStatusAsync();
    Task<AssistantStatusDto> SetConsentAsync(bool accepted);

    /// <exception cref="DDD.Exceptions.AiConsentRequiredException">Chưa đồng ý gửi dữ liệu cho dịch vụ AI.</exception>
    /// <exception cref="DDD.Exceptions.PlanLimitReachedException">Gói miễn phí, hoặc hết lượt trong ngày.</exception>
    /// <exception cref="ArgumentException">Ảnh sai định dạng, quá nặng, hoặc không phải hoá đơn.</exception>
    Task<ReceiptDto> ReadReceiptAsync(byte[] image, CancellationToken cancellationToken = default);

    /// <exception cref="DDD.Exceptions.AiConsentRequiredException">Chưa đồng ý gửi dữ liệu cho dịch vụ AI.</exception>
    /// <exception cref="DDD.Exceptions.PlanLimitReachedException">Gói miễn phí, hoặc hết lượt trong ngày.</exception>
    /// <exception cref="ArgumentException">Câu hỏi trống hoặc quá dài.</exception>
    Task<AnswerDto> AskAsync(AskRequest request, CancellationToken cancellationToken = default);
}

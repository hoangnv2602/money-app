namespace DDD.Assistant;

/// <summary>Server không lưu hội thoại nên client gửi lại các câu trước, câu mới nhất nằm cuối.</summary>
public class AskRequest
{
    public List<AssistantMessageDto> Messages { get; set; } = [];
}

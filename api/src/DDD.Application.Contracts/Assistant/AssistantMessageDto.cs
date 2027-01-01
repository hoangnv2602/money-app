namespace DDD.Assistant;

public class AssistantMessageDto
{
    /// <summary>True là câu của người dùng, false là câu trợ lý đã trả lời.</summary>
    public bool FromUser { get; set; }

    public string Text { get; set; } = string.Empty;
}

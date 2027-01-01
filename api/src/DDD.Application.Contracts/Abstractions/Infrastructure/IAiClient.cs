using DDD.Assistant;

namespace DDD.Abstractions.Infrastructure;

public interface IAiClient
{
    /// <summary>Đọc ảnh, trả JSON đúng <paramref name="schema"/>.</summary>
    /// <exception cref="DDD.Exceptions.ServiceUnavailableException">Dịch vụ AI lỗi hoặc không trả lời được.</exception>
    Task<string> ReadImageAsync(
        byte[] image, string contentType, string instructions, IReadOnlyDictionary<string, object> schema,
        CancellationToken cancellationToken = default);

    /// <summary>Trả lời câu cuối của <paramref name="messages"/>, tự gọi <paramref name="tools"/> để lấy số liệu.</summary>
    /// <exception cref="DDD.Exceptions.ServiceUnavailableException">Dịch vụ AI lỗi hoặc không trả lời được.</exception>
    Task<string> AnswerAsync(
        string instructions, IReadOnlyList<AssistantMessageDto> messages, IReadOnlyList<AiTool> tools,
        CancellationToken cancellationToken = default);
}

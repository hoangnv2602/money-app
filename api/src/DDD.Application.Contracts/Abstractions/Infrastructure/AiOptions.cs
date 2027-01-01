namespace DDD.Abstractions.Infrastructure;

/// <summary>Bỏ trống <see cref="ApiKey"/> là tắt quét hoá đơn và trợ lý; client ẩn hai chức năng đó đi.</summary>
public class AiOptions
{
    public const string SectionName = "Ai";

    public string ApiKey { get; set; } = string.Empty;
    public string Model { get; set; } = "claude-opus-5-6";

    /// <summary>Chỉ đổi khi chạy thử với máy chủ giả.</summary>
    public string BaseUrl { get; set; } = string.Empty;

    public int ReceiptsPerDay { get; set; } = 20;
    public int QuestionsPerDay { get; set; } = 30;

    public bool IsEnabled => !string.IsNullOrWhiteSpace(ApiKey);
}

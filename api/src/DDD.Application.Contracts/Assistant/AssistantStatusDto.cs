namespace DDD.Assistant;

public class AssistantStatusDto
{
    /// <summary>Server đã cấu hình dịch vụ AI chưa; false thì client ẩn hẳn chức năng.</summary>
    public bool IsAvailable { get; set; }

    public bool IsPremium { get; set; }

    /// <summary>Người dùng đã đồng ý gửi dữ liệu cho dịch vụ AI.</summary>
    public bool HasConsented { get; set; }

    public int ReceiptsLeft { get; set; }
    public int QuestionsLeft { get; set; }
}

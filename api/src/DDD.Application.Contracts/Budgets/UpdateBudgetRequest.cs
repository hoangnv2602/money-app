namespace DDD.Budgets;

public class UpdateBudgetRequest
{
    public string? Name { get; set; }
    public decimal? Amount { get; set; }
    public bool? IsActive { get; set; }

    /// <summary>
    /// Bật/tắt lặp lại. Chỉ dùng để NGỪNG lặp (gửi false) hoặc bật lại — kỳ, độ dài và
    /// loại kỳ vẫn cố định từ lúc tạo, không đổi được sau đó.
    /// </summary>
    public bool? IsRecurring { get; set; }
}

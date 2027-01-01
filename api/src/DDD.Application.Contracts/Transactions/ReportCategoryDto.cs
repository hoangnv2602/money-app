namespace DDD.Transactions;

public class ReportCategoryDto
{
    /// <summary>Null là những khoản không gắn danh mục.</summary>
    public Guid? CategoryId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Icon { get; set; }
    public string? Color { get; set; }
    public decimal Amount { get; set; }

    /// <summary>Tỷ trọng trên tổng của bên thu hoặc bên chi, làm tròn 2 chữ số.</summary>
    public decimal Percent { get; set; }

    /// <summary>
    /// Chia nhỏ theo danh mục con. Khoản ghi thẳng vào danh mục cha là một dòng mang id của chính cha, để cộng các
    /// dòng lại đúng bằng <see cref="Amount"/>. Rỗng khi không có danh mục con nào phát sinh.
    /// </summary>
    public List<ReportCategoryDto> Children { get; set; } = [];
}

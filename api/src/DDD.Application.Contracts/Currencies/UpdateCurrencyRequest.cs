namespace DDD.Currencies;

/// <summary>Không có <c>Code</c>: ví/ngân sách lưu thẳng mã này vào dữ liệu đã có, đổi
/// mã sau khi tạo sẽ làm các bản ghi cũ trỏ tới một loại tiền không còn tồn tại nữa.</summary>
public class UpdateCurrencyRequest
{
    public string? Name { get; set; }
    public string? Symbol { get; set; }
    public bool? IsActive { get; set; }
    public int? SortOrder { get; set; }
}

namespace DDD.Domain.Interfaces.Repositories;

/// <summary>
/// Kết quả phân trang chuẩn cho mọi danh sách API. Mỗi trả về nên chứa đủ
/// <see cref="Page"/>, <see cref="PageSize"/> và <see cref="Total"/> để client
/// tính tổng số trang mà không cần gọi thêm.
/// </summary>
public class PaginatedResult<T>
{
    public IEnumerable<T> Items { get; set; } = new List<T>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}

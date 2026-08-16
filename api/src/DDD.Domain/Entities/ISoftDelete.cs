namespace DDD.Domain.Entities;

/// <summary>
/// Dữ liệu tài chính không xoá cứng: người dùng lỡ tay xoá một ví là mất toàn bộ lịch sử
/// giao dịch của ví đó. Bản ghi chỉ được đánh dấu thời điểm xoá và bị lọc khỏi mọi truy vấn
/// bằng query filter trong <c>AppDbContext</c>.
/// </summary>
public interface ISoftDelete
{
    DateTime? DeletedAt { get; set; }
}

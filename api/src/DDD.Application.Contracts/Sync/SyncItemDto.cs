namespace DDD.Sync;

/// <summary>
/// Một bản ghi trong gói thay đổi.
///
/// Bản ghi đã xoá vẫn được gửi xuống, chỉ khác là <see cref="IsDeleted"/> bật và phần
/// dữ liệu để trống — client cần biết là đã xoá thì mới xoá theo được. Không gửi thì máy
/// kia cứ giữ mãi bản ghi mà chủ nhân nó đã bỏ từ lâu.
/// </summary>
public class SyncItemDto<T>
{
    public Guid Id { get; set; }
    public bool IsDeleted { get; set; }
    public DateTime UpdatedAt { get; set; }

    /// <summary>Null khi <see cref="IsDeleted"/> bật.</summary>
    public T? Data { get; set; }
}

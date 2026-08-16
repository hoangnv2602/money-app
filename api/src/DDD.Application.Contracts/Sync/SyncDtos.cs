namespace DDD.Application.Contracts.Sync;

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

/// <summary>Gói thay đổi kể từ mốc client gửi lên.</summary>
public class SyncChangesDto
{
    /// <summary>
    /// Giờ của server tại lúc chụp. Client lưu lại làm mốc cho lần hỏi sau.
    ///
    /// Phải dùng mốc này chứ không dùng giờ máy: hai đồng hồ lệch nhau chỉ vài giây là
    /// đủ để bỏ sót hoặc lặp lại bản ghi ở lần đồng bộ kế tiếp.
    /// </summary>
    public DateTime ServerTime { get; set; }

    /// <summary>Mốc client đã gửi lên; null nghĩa là lần đồng bộ đầu tiên.</summary>
    public DateTime? Since { get; set; }

    /// <summary>
    /// Còn thay đổi chưa gửi hết vì chạm trần số bản ghi mỗi lượt — client phải gọi lại
    /// với <see cref="ServerTime"/> vừa nhận cho tới khi cờ này tắt.
    /// </summary>
    public bool HasMore { get; set; }

    public List<SyncItemDto<object>> Wallets { get; set; } = [];
    public List<SyncItemDto<object>> Transactions { get; set; } = [];
    public List<SyncItemDto<object>> Categories { get; set; } = [];
    public List<SyncItemDto<object>> Budgets { get; set; } = [];
}

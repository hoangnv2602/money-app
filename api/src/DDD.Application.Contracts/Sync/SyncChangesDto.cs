namespace DDD.Sync;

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

    /// <summary>
    /// **Toàn bộ** ví đang được chia sẻ cho mình, không phải phần thay đổi. Máy so với danh
    /// sách của nó: ví mới thì tải lại từ đầu để lấy lịch sử cũ, ví không còn thì xoá đi.
    /// Nhờ vậy bị gỡ quyền không cần bia mộ, và lỡ một lượt đồng bộ vẫn tự đúng lại.
    /// </summary>
    public List<SharedWalletSyncDto> SharedWallets { get; set; } = [];

    public List<SyncItemDto<object>> Wallets { get; set; } = [];
    public List<SyncItemDto<object>> Transactions { get; set; } = [];
    public List<SyncItemDto<object>> Categories { get; set; } = [];
    public List<SyncItemDto<object>> Budgets { get; set; } = [];
}

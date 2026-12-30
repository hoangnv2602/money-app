namespace DDD.Sync;

public interface ISyncService
{
    /// <summary>
    /// Mọi thay đổi của người đang đăng nhập kể từ <paramref name="since"/>.
    /// Bỏ trống = lấy toàn bộ (lần đồng bộ đầu tiên của một thiết bị).
    /// </summary>
    Task<SyncChangesDto> GetChangesAsync(DateTime? since);
}

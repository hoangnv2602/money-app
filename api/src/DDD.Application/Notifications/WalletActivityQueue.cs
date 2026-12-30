using System.Collections.Concurrent;

namespace DDD.Notifications;

/// <summary>
/// Hàng chờ báo thay đổi ở ví dùng chung; job nền lấy ra gửi mỗi phút.
///
/// Không gửi ngay lúc ghi giao dịch vì hai lẽ: người dùng phải chờ Firebase trả lời, và máy
/// vừa có mạng lại sẽ đẩy lên hàng chục giao dịch liền nhau, mỗi cái một thông báo.
///
/// Chỉ nằm trong bộ nhớ: server khởi động lại thì mất tối đa một phút thông báo, còn giao
/// dịch vẫn nguyên và app vẫn đồng bộ về như thường.
/// </summary>
public class WalletActivityQueue
{
    private readonly ConcurrentQueue<WalletActivity> _activities = new();
    private readonly ConcurrentQueue<Guid> _shares = new();

    public void Enqueue(WalletActivity activity) => _activities.Enqueue(activity);

    /// <summary>Lời mời vừa gửi đi hoặc vừa được đồng ý; báo gì thì xem trạng thái lúc gửi.</summary>
    public void EnqueueShare(Guid shareId) => _shares.Enqueue(shareId);

    public IReadOnlyList<WalletActivity> TakeActivities() => TakeAll(_activities);

    public IReadOnlyList<Guid> TakeShares() => TakeAll(_shares);

    private static List<T> TakeAll<T>(ConcurrentQueue<T> queue)
    {
        var items = new List<T>();
        while (queue.TryDequeue(out var item)) items.Add(item);
        return items;
    }
}

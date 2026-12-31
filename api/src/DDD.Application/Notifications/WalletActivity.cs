using DDD.Transactions;

namespace DDD.Notifications;

/// <summary>Một thay đổi giao dịch trong ví, chờ báo cho những người cùng dùng ví đó.</summary>
/// <param name="TransactionKey">
/// Hai vế chuyển tiền dùng chung mã nhóm: xoá một vế là xoá cả hai, mà chỗ xoá chỉ cầm một vế.
/// </param>
/// <param name="SignedAmount">Có dấu theo chiều tiền vào hay ra khỏi ví; null khi là vế chuyển tiền không biết số.</param>
/// <param name="ActorDeviceId">Máy vừa ghi; null khi không do máy nào ghi (giao dịch định kỳ) hoặc không rõ.</param>
public sealed record WalletActivity(
    Guid WalletId,
    Guid ActorId,
    Guid TransactionKey,
    WalletActivityKind Kind,
    decimal? SignedAmount,
    string Description,
    string? ActorDeviceId = null,
    bool IsTransfer = false)
{
    public static WalletActivity Of(
        Transaction transaction, Guid actorId, WalletActivityKind kind, string? actorDeviceId = null) => new(
        transaction.WalletId,
        actorId,
        transaction.TransferGroupId ?? transaction.Id,
        kind,
        transaction.Amount * transaction.TransactionType.BalanceSign(),
        transaction.Description,
        actorDeviceId,
        transaction.TransferGroupId.HasValue);
}

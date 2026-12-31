namespace DDD.Notifications;

/// <summary>
/// Quét toàn hệ thống để gửi push — không nhận customerId từ caller, không đi qua
/// <c>ResourceGuard</c>, vì được job nền gọi định kỳ chứ không phải một request của
/// một khách hàng cụ thể.
/// </summary>
public interface IPushDispatchService
{
    /// <summary>Gửi push cho mọi Reminder đã đến hạn (RemindAt &lt;= now) và đánh dấu đã gửi.</summary>
    Task ProcessDueRemindersAsync(CancellationToken cancellationToken = default);

    /// <summary>Gửi push cho mọi RecurringRule sắp chạy trong 24h tới, mỗi occurrence một lần.</summary>
    Task NotifyUpcomingRecurringRulesAsync(CancellationToken cancellationToken = default);

    /// <summary>
    /// Báo thay đổi ở ví dùng chung cho những người còn lại trong ví, và lời mời cho người
    /// được mời. Mỗi người thay đổi trong một ví chỉ thành một thông báo mỗi lượt.
    /// </summary>
    Task NotifyWalletActivityAsync(CancellationToken cancellationToken = default);

    /// <summary>
    /// Báo cho người có ngân sách vừa chạm mức gần hết hoặc vượt hạn mức, xét những người có
    /// giao dịch đổi từ <paramref name="since"/>. Gọi trùng khoảng thời gian không báo lại.
    /// </summary>
    Task NotifyBudgetAlertsAsync(DateTime since, CancellationToken cancellationToken = default);

    /// <summary>Báo thẻ tín dụng còn nợ sắp tới hạn trả, mỗi kỳ hạn một lần.</summary>
    Task NotifyCreditDueAsync(DateTime now, CancellationToken cancellationToken = default);
}

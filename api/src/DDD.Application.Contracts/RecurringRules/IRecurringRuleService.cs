using DDD.Transactions;

namespace DDD.RecurringRules;

public interface IRecurringRuleService
{
    Task<List<RecurringRuleDto>> GetByCustomerIdAsync(Guid customerId);
    /// <summary>Hoá đơn của người đang đăng nhập, chia nhóm theo hạn trả, hạn gần nhất trước.</summary>
    Task<List<BillGroupDto>> GetMyBillsAsync();

    Task<RecurringRuleDto?> GetByIdAsync(Guid id);
    Task<RecurringRuleDto> CreateAsync(Guid customerId, CreateRecurringRuleRequest request);
    Task<RecurringRuleDto> UpdateAsync(Guid id, UpdateRecurringRuleRequest request);
    Task DeleteAsync(Guid id);
    Task<List<TransactionDto>> ProcessDueRulesAsync();

    /// <summary>
    /// Lõi của <see cref="ProcessDueRulesAsync"/>, không kiểm quyền admin — chỉ dành cho
    /// job nền trong tiến trình server gọi (xem
    /// <c>DDD.HttpApi.Host.BackgroundJobs.PushNotificationSchedulerService</c>), không lộ
    /// qua controller nào. Job nền chạy trong tiến trình, không có request HTTP nên không
    /// có <c>ICurrentUser</c> để mà kiểm — bản thân việc được gọi từ đây đã là đủ tin cậy.
    /// </summary>
    Task<List<TransactionDto>> ProcessDueRulesInternalAsync();
}

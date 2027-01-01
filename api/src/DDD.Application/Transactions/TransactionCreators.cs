using DDD.Customers;
using DDD.Localization;

namespace DDD.Transactions;

/// <summary>Tên người ghi giao dịch, tính theo người đang xem.</summary>
public static class TransactionCreators
{
    public static string DeletedAccountName => Lang.Pick("Tài khoản đã xoá", "Deleted account");

    /// <summary>Giao dịch cũ không ghi người tạo: hồi đó chỉ chủ ví ghi được vào ví.</summary>
    public static Guid? CreatorOf(Transaction transaction) =>
        transaction.CreatedByCustomerId ?? transaction.Wallet?.CustomerId;

    /// <summary>
    /// Trả hàm tra tên; null nghĩa là do chính người đang xem ghi, nên màn hình không cần
    /// nói gì thêm.
    /// </summary>
    public static async Task<Func<Transaction, string?>> NamesForAsync(
        IEnumerable<Transaction> transactions, Guid? viewerId, ICustomerRepository customers)
    {
        var others = transactions
            .Select(CreatorOf)
            .OfType<Guid>()
            .Where(id => id != viewerId)
            .Distinct()
            .ToList();

        // Hầu hết các lượt gọi chỉ có giao dịch của chính mình, khỏi hỏi DB.
        if (others.Count == 0) return _ => null;

        var names = await customers.GetNamesAsync(others);

        return transaction =>
        {
            var creator = CreatorOf(transaction);
            if (creator is null || creator == viewerId) return null;

            return names.TryGetValue(creator.Value, out var name) ? name : DeletedAccountName;
        };
    }
}

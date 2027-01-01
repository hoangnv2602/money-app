using DDD.Localization;

namespace DDD.Transactions;

public partial class TransactionService
{
    public const int MaxImport = 20000;

    public async Task<List<TransactionDto>> ExportAsync(Guid? walletId, DateTime? startDate, DateTime? endDate)
    {
        if (startDate is { } start) EnsureHasTimeZone(start, Lang.Pick("Ngày bắt đầu", "Start date"));
        if (endDate is { } end) EnsureHasTimeZone(end, Lang.Pick("Ngày kết thúc", "End date"));

        var customerId = await ResolveScopeAsync(walletId);
        return await MapAsync(
            (await _transactionRepository.GetAllAsync(customerId, walletId, startDate, endDate)).ToList());
    }

    public async Task<int> ImportAsync(IReadOnlyList<CreateTransactionRequest> requests)
    {
        _guard.RequireCustomerId();
        if (requests.Count == 0) throw new ArgumentException(Lang.Pick(
            "File không có giao dịch nào để nhập.",
            "The file has no transactions to import."));
        if (requests.Count > MaxImport)
            throw new ArgumentException(Lang.Pick(
                $"Mỗi lần nhập tối đa {MaxImport:N0} giao dịch. Hãy tách file nhỏ hơn.",
                $"You can import up to {MaxImport} transactions at a time. Please split the file."));
        if (requests.Any(r => r.Id is null || r.Id == Guid.Empty)
            || requests.Select(r => r.Id).Distinct().Count() != requests.Count)
            throw new ArgumentException(Lang.Pick("Mỗi giao dịch phải có một mã riêng.", "Each transaction needs its own id."));

        // Một file dùng lại vài ví và vài chục danh mục, hỏi database theo từng dòng là hàng nghìn lượt.
        var wallets = new Dictionary<Guid, Wallets.Wallet>();
        foreach (var walletId in requests.Select(r => r.WalletId).Distinct())
        {
            await _guard.EnsureWalletAsync(walletId);
            wallets[walletId] = await _guard.RequireWritableWalletAsync(walletId);
        }

        var transactions = requests.Select(r => BuildNew(r, wallets[r.WalletId])).ToList();
        foreach (var (categoryId, type, walletId) in transactions
                     .Where(t => t.CategoryId.HasValue)
                     .Select(t => (t.CategoryId!.Value, t.TransactionType, t.WalletId))
                     .Distinct())
            await EnsureCategoryMatchesAsync(categoryId, type, walletId);

        var sent = await _transactionRepository.GetExistingIdsAsync(transactions.Select(t => t.Id).ToList());
        var added = transactions.Where(t => !sent.Contains(t.Id)).ToList();
        if (added.Count > 0) await _transactionRepository.AddRangeAsync(added);
        return added.Count;
    }

    public async Task<int> UndoImportAsync(IReadOnlyCollection<Guid> ids) =>
        await _transactionRepository.DeleteRangeAsync(_guard.RequireCustomerId(), ids);
}

using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Localization;

namespace DDD.Transactions;

public class TransactionPhotoService : ITransactionPhotoService
{
    public const int MaxPhotos = 5;
    public const int MaxBytes = 5 * 1024 * 1024;

    /// <summary>Ảnh vừa ghi file mà chưa kịp gắn vào giao dịch thì chưa phải ảnh bỏ đi.</summary>
    private static readonly TimeSpan OrphanAge = TimeSpan.FromDays(1);

    private readonly ITransactionRepository _transactions;
    private readonly IPhotoStorage _storage;
    private readonly ResourceGuard _guard;

    public TransactionPhotoService(
        ITransactionRepository transactions, IPhotoStorage storage, ResourceGuard guard)
    {
        _transactions = transactions;
        _storage = storage;
        _guard = guard;
    }

    public async Task AddAsync(
        Guid transactionId, Guid photoId, byte[] content, CancellationToken cancellationToken = default)
    {
        var transaction = await RequireAsync(transactionId);
        await _guard.RequireEditableTransactionAsync(transaction);

        if (transaction.PhotoIds.Contains(photoId)) return;

        if (transaction.PhotoIds.Count >= MaxPhotos)
            throw new ArgumentException(Lang.Pick(
                $"Mỗi giao dịch đính kèm được tối đa {MaxPhotos} ảnh.",
                $"Each transaction can have at most {MaxPhotos} photos."));
        if (content.Length > MaxBytes)
            throw new ArgumentException(Lang.Pick(
                $"Ảnh không được nặng quá {MaxBytes / 1024 / 1024} MB.",
                $"Photos can't be larger than {MaxBytes / 1024 / 1024} MB."));
        if (ImageContent.TypeOf(content) is null)
            throw new ArgumentException(Lang.Pick(
                "Chỉ nhận ảnh JPG, PNG hoặc WebP.",
                "Only JPG, PNG or WebP photos are supported."));

        // File trước, bản ghi sau: ngược lại mà hỏng giữa chừng thì giao dịch trỏ tới ảnh không có.
        await _storage.SaveAsync(transactionId, photoId, content, cancellationToken);
        await _transactions.AddPhotoAsync(transactionId, photoId);
    }

    public async Task<TransactionPhotoDto> GetAsync(
        Guid transactionId, Guid photoId, CancellationToken cancellationToken = default)
    {
        // Ảnh hoá đơn là chuyện riêng: quản trị xem được giao dịch nhưng không xem ảnh.
        _guard.RequireCustomerId();

        var transaction = await RequireAsync(transactionId);
        await _guard.RequireViewableWalletAsync(transaction.WalletId);

        var content = transaction.PhotoIds.Contains(photoId)
            ? await _storage.ReadAsync(transactionId, photoId, cancellationToken)
            : null;

        return content is not null && ImageContent.TypeOf(content) is { } type
            ? new TransactionPhotoDto(content, type)
            : throw new KeyNotFoundException(Lang.Pick("Không tìm thấy ảnh.", "Photo not found."));
    }

    public async Task DeleteAsync(
        Guid transactionId, Guid photoId, CancellationToken cancellationToken = default)
    {
        var transaction = await RequireAsync(transactionId);
        await _guard.RequireEditableTransactionAsync(transaction);

        if (!transaction.PhotoIds.Contains(photoId)) return;

        await _transactions.RemovePhotoAsync(transactionId, photoId);
        await _storage.DeleteAsync(transactionId, photoId, cancellationToken);
    }

    public async Task<int> RemoveOrphansInternalAsync(CancellationToken cancellationToken = default)
    {
        var stored = await _storage.ListAsync(DateTime.UtcNow - OrphanAge, cancellationToken);
        if (stored.Count == 0) return 0;

        var inUse = await _transactions.GetPhotoIdsAsync(stored.Select(p => p.TransactionId).Distinct());
        var orphans = stored
            .Where(p => !inUse.TryGetValue(p.TransactionId, out var photos) || !photos.Contains(p.PhotoId))
            .ToList();

        foreach (var (transactionId, photoId) in orphans)
            await _storage.DeleteAsync(transactionId, photoId, cancellationToken);

        return orphans.Count;
    }

    private async Task<Transaction> RequireAsync(Guid id) =>
        await _transactions.GetByIdAsync(id) ?? throw new KeyNotFoundException(Lang.Pick(
            "Không tìm thấy giao dịch.",
            "Transaction not found."));
}

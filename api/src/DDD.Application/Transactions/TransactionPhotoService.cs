using DDD.Abstractions.Infrastructure;
using DDD.Common;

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
            throw new ArgumentException($"Mỗi giao dịch đính kèm được tối đa {MaxPhotos} ảnh.");
        if (content.Length > MaxBytes)
            throw new ArgumentException($"Ảnh không được nặng quá {MaxBytes / 1024 / 1024} MB.");
        if (ContentTypeOf(content) is null)
            throw new ArgumentException("Chỉ nhận ảnh JPG, PNG hoặc WebP.");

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

        return content is not null && ContentTypeOf(content) is { } type
            ? new TransactionPhotoDto(content, type)
            : throw new KeyNotFoundException("Không tìm thấy ảnh.");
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
        await _transactions.GetByIdAsync(id) ?? throw new KeyNotFoundException("Không tìm thấy giao dịch.");

    /// <summary>
    /// Đọc từ nội dung chứ không tin Content-Type client gửi: file HTML đội lốt ảnh mà trả lại đúng
    /// kiểu nó tự khai thì chạy được script trên tên miền của API.
    /// </summary>
    private static string? ContentTypeOf(ReadOnlySpan<byte> content)
    {
        if (content.StartsWith((ReadOnlySpan<byte>)[0xFF, 0xD8, 0xFF])) return "image/jpeg";
        if (content.StartsWith((ReadOnlySpan<byte>)[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) return "image/png";
        if (content.Length > 12 && content.StartsWith("RIFF"u8) && content[8..].StartsWith("WEBP"u8)) return "image/webp";

        return null;
    }
}

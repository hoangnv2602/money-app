namespace DDD.Abstractions.Infrastructure;

/// <summary>
/// Nơi giữ file ảnh đính kèm. Khoá gồm cả giao dịch lẫn ảnh: id ảnh do client sinh, nên chỉ dùng id
/// ảnh thì người khác biết id là ghi đè hoặc gắn được ảnh đó vào giao dịch của mình.
/// </summary>
public interface IPhotoStorage
{
    Task SaveAsync(Guid transactionId, Guid photoId, byte[] content, CancellationToken cancellationToken = default);

    /// <summary>Null khi không còn file.</summary>
    Task<byte[]?> ReadAsync(Guid transactionId, Guid photoId, CancellationToken cancellationToken = default);

    Task DeleteAsync(Guid transactionId, Guid photoId, CancellationToken cancellationToken = default);

    /// <summary>Những ảnh ghi trước <paramref name="before"/>, để job dọn dẹp đối chiếu.</summary>
    Task<IReadOnlyList<(Guid TransactionId, Guid PhotoId)>> ListAsync(
        DateTime before, CancellationToken cancellationToken = default);
}

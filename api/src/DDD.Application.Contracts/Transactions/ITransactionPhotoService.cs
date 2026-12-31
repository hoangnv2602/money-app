namespace DDD.Transactions;

public interface ITransactionPhotoService
{
    /// <summary>Gắn một ảnh. Gửi lại cùng id thì không tạo thêm ảnh thứ hai.</summary>
    /// <exception cref="ArgumentException">Không phải ảnh, quá nặng, hoặc giao dịch đã đủ ảnh.</exception>
    /// <exception cref="KeyNotFoundException">Không có giao dịch.</exception>
    Task AddAsync(Guid transactionId, Guid photoId, byte[] content, CancellationToken cancellationToken = default);

    /// <exception cref="KeyNotFoundException">Không có giao dịch hoặc ảnh.</exception>
    Task<TransactionPhotoDto> GetAsync(
        Guid transactionId, Guid photoId, CancellationToken cancellationToken = default);

    Task DeleteAsync(Guid transactionId, Guid photoId, CancellationToken cancellationToken = default);

    /// <summary>
    /// Xoá file của những giao dịch không còn: xoá giao dịch, xoá ví, xoá tài khoản đều để file lại.
    /// Trả về số file đã xoá.
    /// </summary>
    Task<int> RemoveOrphansInternalAsync(CancellationToken cancellationToken = default);
}

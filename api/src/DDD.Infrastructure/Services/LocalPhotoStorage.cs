using DDD.Abstractions.Infrastructure;

namespace DDD.Infrastructure.Services;

/// <summary>Giữ ảnh trong một thư mục trên máy chủ: <c>{gốc}/{giao dịch}/{ảnh}</c>.</summary>
public class LocalPhotoStorage : IPhotoStorage
{
    private readonly string _root;

    public LocalPhotoStorage(StorageOptions options)
    {
        _root = Path.GetFullPath(options.PhotoPath);
        Directory.CreateDirectory(_root);
    }

    public async Task SaveAsync(
        Guid transactionId, Guid photoId, byte[] content, CancellationToken cancellationToken = default)
    {
        var path = PathOf(transactionId, photoId);
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);

        // Ghi ra file tạm rồi đổi tên: server tắt giữa chừng thì không để lại nửa tấm ảnh.
        var temporary = $"{path}.{Guid.NewGuid():N}.tmp";
        await File.WriteAllBytesAsync(temporary, content, cancellationToken);
        File.Move(temporary, path, overwrite: true);
    }

    public async Task<byte[]?> ReadAsync(
        Guid transactionId, Guid photoId, CancellationToken cancellationToken = default)
    {
        var path = PathOf(transactionId, photoId);
        return File.Exists(path) ? await File.ReadAllBytesAsync(path, cancellationToken) : null;
    }

    public Task DeleteAsync(Guid transactionId, Guid photoId, CancellationToken cancellationToken = default)
    {
        var path = PathOf(transactionId, photoId);
        var folder = Path.GetDirectoryName(path)!;
        if (!Directory.Exists(folder)) return Task.CompletedTask;

        File.Delete(path);
        if (!Directory.EnumerateFileSystemEntries(folder).Any()) Directory.Delete(folder);

        return Task.CompletedTask;
    }

    public Task<IReadOnlyList<(Guid TransactionId, Guid PhotoId)>> ListAsync(
        DateTime before, CancellationToken cancellationToken = default)
    {
        var found = new List<(Guid, Guid)>();

        foreach (var file in new DirectoryInfo(_root).EnumerateFiles("*", SearchOption.AllDirectories))
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (file.LastWriteTimeUtc >= before) continue;

            // Tên lạ thì để yên, không phải file do lớp này ghi.
            if (Guid.TryParseExact(file.Directory?.Name, "N", out var transactionId)
                && Guid.TryParseExact(file.Name, "N", out var photoId))
                found.Add((transactionId, photoId));
        }

        return Task.FromResult<IReadOnlyList<(Guid, Guid)>>(found);
    }

    private string PathOf(Guid transactionId, Guid photoId) =>
        Path.Combine(_root, transactionId.ToString("N"), photoId.ToString("N"));
}

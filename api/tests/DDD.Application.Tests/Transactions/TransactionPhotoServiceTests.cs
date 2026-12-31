using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.Common;
using DDD.Exceptions;
using DDD.Infrastructure.Services;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Transactions;

public class TransactionPhotoServiceTests : IDisposable
{
    private static readonly Guid Me = Guid.NewGuid();
    private static readonly Guid Other = Guid.NewGuid();
    private static readonly byte[] Jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3];

    private readonly ITransactionRepository _transactions = Substitute.For<ITransactionRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();
    private readonly IWalletShareRepository _shares = Substitute.For<IWalletShareRepository>();
    private readonly ICurrentUser _user = Substitute.For<ICurrentUser>();
    private readonly string _folder = Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N"));
    private readonly LocalPhotoStorage _storage;

    public TransactionPhotoServiceTests()
    {
        _user.IsAuthenticated.Returns(true);
        _user.CustomerId.Returns(Me);
        _storage = new LocalPhotoStorage(new StorageOptions { PhotoPath = _folder });

        _transactions.When(t => t.AddPhotoAsync(Arg.Any<Guid>(), Arg.Any<Guid>())).Do(call =>
            _transactions.GetByIdAsync(call.ArgAt<Guid>(0)).Result!.PhotoIds.Add(call.ArgAt<Guid>(1)));
    }

    public void Dispose() => Directory.Delete(_folder, recursive: true);

    private TransactionPhotoService Service() =>
        new(_transactions, _storage, new ResourceGuard(_user, _wallets, _shares));

    private Transaction Arrange(Guid owner, int photos = 0)
    {
        var wallet = new Wallet { Id = Guid.NewGuid(), CustomerId = owner, Name = "Ví", Currency = "VND" };
        var transaction = new Transaction
        {
            Id = Guid.NewGuid(),
            WalletId = wallet.Id,
            PhotoIds = Enumerable.Range(0, photos).Select(_ => Guid.NewGuid()).ToList()
        };
        _wallets.GetByIdAsync(wallet.Id).Returns(wallet);
        _transactions.GetByIdAsync(transaction.Id).Returns(transaction);
        return transaction;
    }

    [Fact]
    public async Task A_photo_can_be_read_back_after_adding()
    {
        var transaction = Arrange(Me);
        var photo = Guid.NewGuid();

        await Service().AddAsync(transaction.Id, photo, Jpeg);
        var read = await Service().GetAsync(transaction.Id, photo);

        Assert.Equal(Jpeg, read.Content);
        Assert.Equal("image/jpeg", read.ContentType);
    }

    [Fact]
    public async Task Sending_the_same_photo_twice_keeps_one()
    {
        var transaction = Arrange(Me);
        var photo = Guid.NewGuid();

        await Service().AddAsync(transaction.Id, photo, Jpeg);
        await Service().AddAsync(transaction.Id, photo, Jpeg);

        await _transactions.Received(1).AddPhotoAsync(transaction.Id, photo);
    }

    [Fact]
    public async Task Someone_elses_transaction_is_closed_for_reading_and_writing()
    {
        var transaction = Arrange(Other, photos: 1);
        var photo = transaction.PhotoIds[0];
        await _storage.SaveAsync(transaction.Id, photo, Jpeg);

        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Service().GetAsync(transaction.Id, photo));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Service().AddAsync(transaction.Id, Guid.NewGuid(), Jpeg));
        await Assert.ThrowsAsync<ForbiddenAccessException>(() => Service().DeleteAsync(transaction.Id, photo));
        Assert.NotNull(await _storage.ReadAsync(transaction.Id, photo));
    }

    /// <summary>Biết id ảnh của người khác cũng không đọc được nó qua giao dịch của mình.</summary>
    [Fact]
    public async Task A_photo_of_another_transaction_is_not_found()
    {
        var theirs = Arrange(Other, photos: 1);
        await _storage.SaveAsync(theirs.Id, theirs.PhotoIds[0], Jpeg);
        var mine = Arrange(Me);

        await Assert.ThrowsAsync<KeyNotFoundException>(() => Service().GetAsync(mine.Id, theirs.PhotoIds[0]));

        await Service().AddAsync(mine.Id, theirs.PhotoIds[0], [.. Jpeg, 9]);
        Assert.Equal(Jpeg, await _storage.ReadAsync(theirs.Id, theirs.PhotoIds[0]));
    }

    [Fact]
    public async Task Admins_do_not_see_photos()
    {
        var transaction = Arrange(Me, photos: 1);
        await _storage.SaveAsync(transaction.Id, transaction.PhotoIds[0], Jpeg);
        _user.CustomerId.Returns((Guid?)null);
        _user.IsAdmin.Returns(true);

        await Assert.ThrowsAnyAsync<Exception>(() => Service().GetAsync(transaction.Id, transaction.PhotoIds[0]));
    }

    [Fact]
    public async Task Rejects_files_that_are_not_images_too_big_or_too_many()
    {
        var transaction = Arrange(Me);
        var full = Arrange(Me, photos: TransactionPhotoService.MaxPhotos);

        await Assert.ThrowsAsync<ArgumentException>(() =>
            Service().AddAsync(transaction.Id, Guid.NewGuid(), "<html><script>"u8.ToArray()));
        await Assert.ThrowsAsync<ArgumentException>(() =>
            Service().AddAsync(transaction.Id, Guid.NewGuid(), [.. Jpeg, .. new byte[TransactionPhotoService.MaxBytes]]));
        await Assert.ThrowsAsync<ArgumentException>(() => Service().AddAsync(full.Id, Guid.NewGuid(), Jpeg));
    }

    [Fact]
    public async Task Cleanup_removes_only_old_files_no_transaction_points_to()
    {
        var alive = Arrange(Me, photos: 1);
        var gone = (Transaction: Guid.NewGuid(), Photo: Guid.NewGuid());
        var fresh = (Transaction: Guid.NewGuid(), Photo: Guid.NewGuid());
        await _storage.SaveAsync(alive.Id, alive.PhotoIds[0], Jpeg);
        await _storage.SaveAsync(gone.Transaction, gone.Photo, Jpeg);
        foreach (var file in Directory.GetFiles(_folder, "*", SearchOption.AllDirectories))
            File.SetLastWriteTimeUtc(file, DateTime.UtcNow.AddDays(-3));
        await _storage.SaveAsync(fresh.Transaction, fresh.Photo, Jpeg);
        _transactions.GetPhotoIdsAsync(Arg.Any<IEnumerable<Guid>>())
            .Returns(new Dictionary<Guid, List<Guid>> { [alive.Id] = alive.PhotoIds });

        Assert.Equal(1, await Service().RemoveOrphansInternalAsync());

        Assert.NotNull(await _storage.ReadAsync(alive.Id, alive.PhotoIds[0]));
        Assert.Null(await _storage.ReadAsync(gone.Transaction, gone.Photo));
        Assert.NotNull(await _storage.ReadAsync(fresh.Transaction, fresh.Photo));
    }
}

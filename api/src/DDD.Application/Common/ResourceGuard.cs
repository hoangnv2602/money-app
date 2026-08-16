using DDD.Application.Contracts.Abstractions;
using DDD.Application.Contracts.Exceptions;
using DDD.Domain.Interfaces.Repositories;

namespace DDD.Application.Common;

/// <summary>
/// Checks that the customer behind the current request actually owns the resource being
/// touched. Admins bypass the checks — the web admin manages every customer's data.
/// </summary>
public class ResourceGuard
{
    private readonly ICurrentUser _currentUser;
    private readonly IWalletRepository _walletRepository;

    public ResourceGuard(
        ICurrentUser currentUser,
        IWalletRepository walletRepository)
    {
        _currentUser = currentUser;
        _walletRepository = walletRepository;
    }

    /// <summary>Customer id of the caller. Admin tokens have none, so this throws for them.</summary>
    public Guid RequireCustomerId()
    {
        return _currentUser.CustomerId
            ?? throw new ForbiddenAccessException("This endpoint is only available to customer accounts.");
    }

    public bool IsAdmin => _currentUser.IsAdmin;

    /// <summary>
    /// Scope used when reading data that mixes shared rows with per-customer rows
    /// (categories). Null means "no scoping" — the web admin sees every row.
    /// </summary>
    public Guid? CustomerScope => _currentUser.IsAdmin ? null : RequireCustomerId();

    /// <summary>Catalog data (plans, categories) may only be changed by the web admin.</summary>
    public void EnsureAdmin()
    {
        if (!_currentUser.IsAdmin)
            throw new ForbiddenAccessException("This action requires an admin account.");
    }

    public void EnsureCustomer(Guid customerId)
    {
        if (_currentUser.IsAdmin) return;

        if (_currentUser.CustomerId != customerId)
            throw new ForbiddenAccessException();
    }

    public async Task EnsureWalletAsync(Guid walletId)
    {
        if (_currentUser.IsAdmin) return;

        var wallet = await _walletRepository.GetByIdAsync(walletId)
            ?? throw new KeyNotFoundException("Wallet not found");

        if (wallet.CustomerId != _currentUser.CustomerId)
            throw new ForbiddenAccessException();
    }
}

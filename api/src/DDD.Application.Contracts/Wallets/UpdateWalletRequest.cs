namespace DDD.Wallets;

public class UpdateWalletRequest
{
    public string? Name { get; set; }
    public string? Color { get; set; }
    public string? BankName { get; set; }
    public decimal? InitialBalance { get; set; }
    public bool? IsDefault { get; set; }
    public bool? IsActive { get; set; }
    public bool? ExcludeFromTotal { get; set; }
}

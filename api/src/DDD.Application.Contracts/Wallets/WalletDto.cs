namespace DDD.Wallets;

public class WalletDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public string Name { get; set; } = string.Empty;

    /// <summary>Số dư ban đầu khi tạo ví.</summary>
    public decimal InitialBalance { get; set; }

    /// <summary>Số dư hiện tại = số dư ban đầu + tổng phát sinh của các giao dịch.</summary>
    public decimal Balance { get; set; }

    public string Currency { get; set; } = "VND";
    public string Color { get; set; } = string.Empty;

    /// <summary>1=Cash, 2=Bank, 3=EWallet, 4=Savings</summary>
    public int WalletType { get; set; }

    public string? BankName { get; set; }
    public string? Note { get; set; }
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public bool ExcludeFromTotal { get; set; }

    /// <summary>Thời điểm tạo ví — client dùng để sắp xếp và hiển thị.</summary>
    public DateTime CreatedAt { get; set; }
}

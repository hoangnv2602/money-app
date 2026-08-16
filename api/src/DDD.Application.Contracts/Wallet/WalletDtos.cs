namespace DDD.Application.Contracts.Wallet;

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
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public bool ExcludeFromTotal { get; set; }

    /// <summary>Thời điểm tạo ví — client dùng để sắp xếp và hiển thị.</summary>
    public DateTime CreatedAt { get; set; }
}

public class CreateWalletRequest
{
    /// <summary>
    /// Id do client sinh, dùng khi tạo bản ghi lúc không có mạng.
    ///
    /// Bỏ trống thì server tự sinh như trước. Gửi lên mà id đã tồn tại thì server trả
    /// lại chính bản ghi đó thay vì báo lỗi — hàng đợi ngoại tuyến có thể gửi lại cùng
    /// một thao tác (mạng chập chờn, app bị kill giữa chừng), gửi hai lần phải ra một
    /// bản ghi chứ không phải hai.
    /// </summary>
    public Guid? Id { get; set; }

    public string Name { get; set; } = string.Empty;
    public string Currency { get; set; } = "VND";
    public string Color { get; set; } = "#2563EB";
    public int WalletType { get; set; } = 1;
    public string? BankName { get; set; }

    /// <summary>Số tiền đang có trong ví tại thời điểm tạo.</summary>
    public decimal InitialBalance { get; set; } = 0;

    public bool IsDefault { get; set; }
    public bool ExcludeFromTotal { get; set; }
}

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

/// <summary>
/// Tổng số dư của một người dùng. Cố tình KHÔNG gộp thành một con số duy nhất: mỗi ví
/// có loại tiền riêng, cộng thẳng VND với USD là ra số vô nghĩa. Client hiển thị từng
/// dòng theo loại tiền.
/// </summary>
public class WalletSummaryDto
{
    public List<CurrencyTotalDto> Totals { get; set; } = [];

    /// <summary>Số ví bị loại khỏi tổng do bật ExcludeFromTotal.</summary>
    public int ExcludedWalletCount { get; set; }
}

public class CurrencyTotalDto
{
    public string Currency { get; set; } = string.Empty;
    public decimal Total { get; set; }
    public int WalletCount { get; set; }
}

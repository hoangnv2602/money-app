namespace DDD.Transactions;

public class RenameDebtPersonRequest
{
    public string Name { get; set; } = string.Empty;

    /// <summary>Trùng tên một người đã có thì hai người được gộp làm một.</summary>
    public string NewName { get; set; } = string.Empty;
}

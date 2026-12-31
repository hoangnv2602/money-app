namespace DDD.RecurringRules;

public class BillGroupDto
{
    /// <summary>overdue, soon (trong 7 ngày), later hoặc finished. Nhóm rỗng thì không trả về.</summary>
    public string Key { get; set; } = string.Empty;

    /// <summary>Tổng phải trả, tách theo loại tiền. Rỗng ở nhóm đã kết thúc.</summary>
    public List<BillTotalDto> Totals { get; set; } = [];

    public List<RecurringRuleDto> Bills { get; set; } = [];
}

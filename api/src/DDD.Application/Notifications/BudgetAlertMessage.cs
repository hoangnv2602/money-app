using DDD.Budgets;

namespace DDD.Notifications;

public static class BudgetAlertMessage
{
    public static string Title(Budget budget) => $"Ngân sách {budget.Name}";

    public static string Body(Budget budget, decimal spent)
    {
        var limit = PushMoney.Format(budget.Amount, budget.Currency);

        if (spent > budget.Amount)
            return $"Đã vượt {PushMoney.Format(spent - budget.Amount, budget.Currency)} so với hạn mức {limit}.";

        if (spent == budget.Amount)
            return $"Đã dùng hết hạn mức {limit}.";

        // Làm tròn xuống: 99,6% mà ghi 100% thì mâu thuẫn với phần "còn lại" ngay sau đó.
        var percent = Math.Floor(spent / budget.Amount * 100);
        return $"Đã dùng {percent:0}%, còn {PushMoney.Format(budget.Amount - spent, budget.Currency)} "
            + $"đến hết ngày {budget.EndDate:dd/MM}.";
    }
}

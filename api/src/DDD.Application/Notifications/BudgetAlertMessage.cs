using DDD.Budgets;
using DDD.Localization;

namespace DDD.Notifications;

public static class BudgetAlertMessage
{
    public static string Title(Budget budget) => Lang.Pick(
        $"Ngân sách {budget.Name}",
        $"{(budget.IsRemaining ? Lang.Pick("Các danh mục còn lại", "Remaining categories") : Lang.Name(budget.Name))} budget");

    public static string Body(Budget budget, decimal spent)
    {
        var limit = PushMoney.Format(budget.Amount, budget.Currency);

        if (spent > budget.Amount)
            return Lang.Pick(
                $"Đã vượt {PushMoney.Format(spent - budget.Amount, budget.Currency)} so với hạn mức {limit}.",
                $"{PushMoney.Format(spent - budget.Amount, budget.Currency)} over the {limit} limit.");

        if (spent == budget.Amount)
            return Lang.Pick($"Đã dùng hết hạn mức {limit}.", $"You've used the whole {limit} limit.");

        // Làm tròn xuống: 99,6% mà ghi 100% thì mâu thuẫn với phần "còn lại" ngay sau đó.
        var percent = Math.Floor(spent / budget.Amount * 100);
        var left = PushMoney.Format(budget.Amount - spent, budget.Currency);
        var lastDay = Lang.ShortDate(budget.EndDate);
        return Lang.Pick(
            $"Đã dùng {percent:0}%, còn {left} đến hết ngày {lastDay}.",
            $"{percent:0}% used, {left} left until {lastDay}.");
    }
}

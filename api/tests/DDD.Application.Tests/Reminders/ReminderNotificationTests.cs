using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.Budgets;
using DDD.Common;
using DDD.Devices;
using DDD.Notifications;
using DDD.RecurringRules;
using DDD.Reminders;
using DDD.Wallets;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;

namespace DDD.Application.Tests.Reminders;

/// <summary>"Đã báo" và "đã làm xong" là hai chuyện khác nhau.</summary>
public class ReminderNotificationTests
{
    private static readonly Guid CustomerId = Guid.NewGuid();

    private readonly IReminderRepository _reminders = Substitute.For<IReminderRepository>();
    private readonly IRecurringRuleRepository _rules = Substitute.For<IRecurringRuleRepository>();
    private readonly IWalletRepository _wallets = Substitute.For<IWalletRepository>();

    private static Reminder Due() => new()
    {
        CustomerId = CustomerId, Title = "Đóng tiền nhà", RemindAt = DateTime.UtcNow.AddMinutes(-1)
    };

    [Fact]
    public async Task Job_records_the_notification_without_marking_the_reminder_done()
    {
        var reminder = Due();
        _reminders.GetPendingAsync(Arg.Any<DateTime>()).Returns([reminder]);
        var devices = Substitute.For<ICustomerDeviceRepository>();
        devices.GetActiveByCustomerIdAsync(CustomerId).Returns([]);
        var notices = Substitute.For<IAppNotificationRepository>();
        var service = new PushDispatchService(_reminders, _rules, devices,
            Substitute.For<DDD.WalletShares.IWalletShareRepository>(),
            Substitute.For<DDD.Customers.ICustomerRepository>(),
            Substitute.For<DDD.Budgets.IBudgetRepository>(),
            Substitute.For<DDD.Transactions.ITransactionRepository>(),
            Substitute.For<DDD.Wallets.IWalletRepository>(),
            new WalletActivityQueue(),
            Substitute.For<IPushNotificationService>(),
            notices,
            NullLogger<PushDispatchService>.Instance);

        await service.ProcessDueRemindersAsync();

        await _reminders.Received(1).MarkAsNotifiedAsync(reminder.Id);
        Assert.False(reminder.IsSent);
        // Không máy nào nhận được push thì vẫn phải xem lại được trong app.
        await notices.Received(1).AddAsync(Arg.Is<AppNotification>(n =>
            n.CustomerId == CustomerId && n.Type == "reminder" && n.Title == reminder.Title && n.ReadAt == null));
    }

    [Fact]
    public async Task Moving_the_reminder_makes_it_notify_again()
    {
        var reminder = Due();
        reminder.NotifiedAt = DateTime.UtcNow;
        _reminders.GetByIdAsync(reminder.Id).Returns(reminder);

        var user = Substitute.For<ICurrentUser>();
        user.IsAuthenticated.Returns(true);
        user.CustomerId.Returns(CustomerId);
        var service = new ReminderService(_reminders, Substitute.For<IBudgetRepository>(), _wallets,
            _rules, new ResourceGuard(user, _wallets, Substitute.For<DDD.WalletShares.IWalletShareRepository>()));

        await service.UpdateAsync(reminder.Id, new UpdateReminderRequest { Title = "Tiền nhà" });
        Assert.NotNull(reminder.NotifiedAt);

        await service.UpdateAsync(reminder.Id,
            new UpdateReminderRequest { RemindAt = DateTime.UtcNow.AddDays(1) });
        Assert.Null(reminder.NotifiedAt);
    }
}

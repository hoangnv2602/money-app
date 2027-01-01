using DDD.Abstractions;
using DDD.Abstractions.Infrastructure;
using DDD.Assistant;
using DDD.Budgets;
using DDD.Categories;
using DDD.Common;
using DDD.Customers;
using DDD.Exceptions;
using DDD.Subscriptions;
using DDD.Transactions;
using DDD.Wallets;
using DDD.WalletShares;
using NSubstitute;

namespace DDD.Application.Tests.Assistant;

public class AssistantServiceTests
{
    private static readonly Guid Me = Guid.NewGuid();
    private static readonly byte[] Jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3];

    private readonly IAiClient _ai = Substitute.For<IAiClient>();
    private readonly IAiUsageRepository _usage = Substitute.For<IAiUsageRepository>();
    private readonly ICustomerRepository _customers = Substitute.For<ICustomerRepository>();
    private readonly IPlanLimitService _plan = Substitute.For<IPlanLimitService>();
    private readonly ICurrentUser _user = Substitute.For<ICurrentUser>();
    private readonly AiOptions _options = new() { ApiKey = "test" };
    private readonly Customer _customer = new() { Id = Me, AiConsentAt = DateTime.UtcNow };

    public AssistantServiceTests()
    {
        _user.IsAuthenticated.Returns(true);
        _user.CustomerId.Returns(Me);
        _customers.GetByIdAsync(Me).Returns(_customer);
        _plan.GetAsync(Me).Returns(new PlanLimitsDto { IsPremium = true });
        _usage.TryTakeAsync(Me, Arg.Any<DateOnly>(), Arg.Any<AiFeature>(), Arg.Any<int>()).Returns(true);
        _ai.AnswerAsync(default!, default!, default!).ReturnsForAnyArgs("Bạn đã chi 1.000 đ.");
    }

    private AssistantService Service()
    {
        var guard = new ResourceGuard(_user, Substitute.For<IWalletRepository>(), Substitute.For<IWalletShareRepository>());
        var tools = new AssistantTools(
            Substitute.For<ITransactionService>(), Substitute.For<IWalletService>(), Substitute.For<IBudgetService>(),
            Substitute.For<ICategoryService>(), guard);
        return new AssistantService(
            _ai, _options, tools, _usage, _customers, Substitute.For<ICategoryRepository>(), _plan, guard);
    }

    private static AskRequest Ask(params (bool FromUser, string Text)[] messages) =>
        new() { Messages = messages.Select(m => new AssistantMessageDto { FromUser = m.FromUser, Text = m.Text }).ToList() };

    private async Task AssertNothingSentAsync<T>(Func<Task> act) where T : Exception
    {
        await Assert.ThrowsAsync<T>(act);
        Assert.Empty(_ai.ReceivedCalls());
    }

    [Fact]
    public async Task Sends_nothing_before_the_user_consents()
    {
        _customer.AiConsentAt = null;

        await AssertNothingSentAsync<AiConsentRequiredException>(() => Service().AskAsync(Ask((true, "hi"))));
        await AssertNothingSentAsync<AiConsentRequiredException>(() => Service().ReadReceiptAsync(Jpeg));
    }

    [Fact]
    public async Task Sends_nothing_on_the_free_plan_without_a_key_or_out_of_quota()
    {
        _usage.TryTakeAsync(Me, Arg.Any<DateOnly>(), AiFeature.Question, _options.QuestionsPerDay).Returns(false);
        await AssertNothingSentAsync<PlanLimitReachedException>(() => Service().AskAsync(Ask((true, "hi"))));

        _plan.GetAsync(Me).Returns(new PlanLimitsDto { IsPremium = false });
        await AssertNothingSentAsync<PlanLimitReachedException>(() => Service().ReadReceiptAsync(Jpeg));

        _options.ApiKey = "";
        await AssertNothingSentAsync<ServiceUnavailableException>(() => Service().AskAsync(Ask((true, "hi"))));
    }

    [Fact]
    public async Task Bad_input_does_not_cost_a_turn()
    {
        await AssertNothingSentAsync<ArgumentException>(() => Service().ReadReceiptAsync("<html>"u8.ToArray()));
        await AssertNothingSentAsync<ArgumentException>(() => Service().AskAsync(Ask((true, "hi"), (false, "chào"))));
        await AssertNothingSentAsync<ArgumentException>(() => Service().AskAsync(Ask((true, new string('a', 1001)))));

        await _usage.DidNotReceiveWithAnyArgs().TryTakeAsync(default, default, default, default);
    }

    [Fact]
    public async Task Long_conversations_are_trimmed_to_start_with_the_user()
    {
        var turns = Enumerable.Range(0, 21).Select(i => (i % 2 == 0, $"câu {i}")).ToArray();

        await Service().AskAsync(Ask(turns));

        var sent = (IReadOnlyList<AssistantMessageDto>)_ai.ReceivedCalls().Single().GetArguments()[1]!;
        Assert.True(sent[0].FromUser);
        Assert.Equal("câu 20", sent[^1].Text);
        Assert.Equal(11, sent.Count);
    }

    [Fact]
    public async Task Consent_can_be_given_and_withdrawn()
    {
        _customer.AiConsentAt = null;

        Assert.True((await Service().SetConsentAsync(true)).HasConsented);
        Assert.False((await Service().SetConsentAsync(false)).HasConsented);
        await _customers.Received(2).UpdateAsync(_customer);
    }
}

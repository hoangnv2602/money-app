using DDD.Transactions;

namespace DDD.Events;

public record EventFlowRow(Guid EventId, string Currency, TransactionType Type, decimal Amount);

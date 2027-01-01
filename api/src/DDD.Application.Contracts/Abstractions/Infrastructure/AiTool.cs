using System.Text.Json;

namespace DDD.Abstractions.Infrastructure;

/// <summary>Một việc AI được phép gọi. <paramref name="Properties"/> là JSON Schema của từng tham số, tham số nào cũng tuỳ chọn.</summary>
public record AiTool(
    string Name,
    string Description,
    IReadOnlyDictionary<string, object> Properties,
    Func<IReadOnlyDictionary<string, JsonElement>, Task<string>> Run);

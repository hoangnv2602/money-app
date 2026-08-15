namespace DDD.Application.Contracts.Common;

/// <summary>
/// Envelope every API response is wrapped in, per docs/conventions.md.
/// </summary>
public class ApiResponse
{
    public bool Success { get; init; }

    public object? Data { get; init; }

    public ApiError? Error { get; init; }

    public ApiMeta? Meta { get; init; }

    public static ApiResponse Ok(object? data, ApiMeta? meta = null)
        => new() { Success = true, Data = data, Meta = meta };

    public static ApiResponse Fail(ApiError error)
        => new() { Success = false, Data = null, Error = error };
}

public class ApiError
{
    /// <summary>Machine-readable code, e.g. FORBIDDEN, NOT_FOUND, VALIDATION_ERROR.</summary>
    public string Code { get; init; } = string.Empty;

    public string Message { get; init; } = string.Empty;

    /// <summary>Correlation id for looking the failure up in the logs.</summary>
    public string? TraceId { get; init; }

    /// <summary>Only populated outside production.</summary>
    public string? Detail { get; init; }

    /// <summary>Field-level validation messages, keyed by field name.</summary>
    public IDictionary<string, string[]>? ValidationErrors { get; init; }
}

public class ApiMeta
{
    public int Page { get; init; }

    public int PageSize { get; init; }

    public int Total { get; init; }

    public int TotalPages => PageSize > 0 ? (int)Math.Ceiling(Total / (double)PageSize) : 0;
}

using DDD.Localization;
using System.Diagnostics;
using System.Net;
using System.Text.Json.Serialization;
using System.Text.Json;
using DDD.Common;
using DDD.Exceptions;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace DDD.HttpApi.Host.Middleware;

/// <summary>
/// Global exception handling middleware for production ASP.NET Core applications.
/// Catches all unhandled exceptions and returns consistent JSON error responses.
/// </summary>
public class ExceptionHandlingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<ExceptionHandlingMiddleware> _logger;
    private readonly IHostEnvironment _environment;
    private readonly bool _includeDetails;

    public ExceptionHandlingMiddleware(
        RequestDelegate next,
        ILogger<ExceptionHandlingMiddleware> logger,
        IHostEnvironment environment)
    {
        _next = next;
        _logger = logger;
        _environment = environment;
        _includeDetails = !environment.IsProduction();
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            await HandleExceptionAsync(context, ex);
        }
    }

    private async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        var traceId = Activity.Current?.Id ?? context.TraceIdentifier;

        var errorResponse = exception switch
        {
            // Hết hạn mức thiết bị: 403 kèm danh sách thiết bị, vì lúc này người dùng chưa
            // có token để tự gọi GET /api/devices mà xem.
            DeviceLimitReachedException deviceEx => new ErrorResponse
            {
                StatusCode = (int)HttpStatusCode.Forbidden,
                Message = deviceEx.Message,
                ErrorCode = "DEVICE_LIMIT_REACHED",
                TraceId = traceId,
                Devices = deviceEx.Devices,
                MaxDevices = deviceEx.MaxDevices
            },

            // Entity Framework Core - DbUpdateException
            DbUpdateException dbEx => HandleDbUpdateException(dbEx, traceId),

            // Npgsql PostgreSQL exception
            PostgresException pgEx => HandlePostgresException(pgEx, traceId),

            // Fallback - general exception
            _ => HandleGeneralException(exception, traceId)
        };

        // Log based on severity
        LogException(exception, errorResponse);

        // Write JSON response in the same envelope the success path uses
        context.Response.ContentType = "application/json";
        context.Response.StatusCode = errorResponse.StatusCode;

        var jsonOptions = new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
            DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull
        };

        var envelope = ApiResponse.Fail(new ApiError
        {
            Code = errorResponse.ErrorCode,
            Message = errorResponse.Message,
            TraceId = errorResponse.TraceId,
            Detail = errorResponse.Detail,
            ValidationErrors = errorResponse.ValidationErrors,
            Devices = errorResponse.Devices,
            MaxDevices = errorResponse.MaxDevices
        });

        await context.Response.WriteAsync(JsonSerializer.Serialize(envelope, jsonOptions));
    }

    private ErrorResponse HandleDbUpdateException(DbUpdateException exception, string traceId)
    {
        // Unwrap the inner exception to check for PostgresException
        var innerException = exception.InnerException;

        if (innerException is PostgresException pgException)
        {
            return HandlePostgresException(pgException, traceId);
        }

        // Check for specific DbUpdateException scenarios
        var message = exception.Message;

        if (message.Contains("FOREIGN KEY", StringComparison.OrdinalIgnoreCase))
        {
            return new ErrorResponse
            {
                StatusCode = (int)HttpStatusCode.BadRequest,
                Message = Lang.Pick(
                    "Dữ liệu liên quan không còn hoặc đã bị xoá.",
                    "Related data no longer exists or has been deleted."),
                ErrorCode = "FOREIGN_KEY_VIOLATION",
                TraceId = traceId,
                Detail = _includeDetails ? exception.Message : null
            };
        }

        if (message.Contains("UNIQUE", StringComparison.OrdinalIgnoreCase))
        {
            return new ErrorResponse
            {
                StatusCode = (int)HttpStatusCode.BadRequest,
                Message = Lang.Pick("Giá trị này đã có rồi.", "This value already exists."),
                ErrorCode = "UNIQUE_CONSTRAINT_VIOLATION",
                TraceId = traceId,
                Detail = _includeDetails ? exception.Message : null
            };
        }

        if (message.Contains("CHECK", StringComparison.OrdinalIgnoreCase) ||
            message.Contains("violation", StringComparison.OrdinalIgnoreCase))
        {
            return new ErrorResponse
            {
                StatusCode = (int)HttpStatusCode.BadRequest,
                Message = Lang.Pick(
                    "Dữ liệu không hợp lệ, hãy kiểm tra lại.",
                    "Some information is invalid. Please check it again."),
                ErrorCode = "CONSTRAINT_VIOLATION",
                TraceId = traceId,
                Detail = _includeDetails ? exception.Message : null
            };
        }

        // Default DbUpdateException
        return new ErrorResponse
        {
            StatusCode = (int)HttpStatusCode.BadRequest,
            Message = Lang.Pick("Không lưu được, hãy thử lại.", "Couldn't save. Please try again."),
            ErrorCode = "DB_UPDATE_FAILURE",
            TraceId = traceId,
            Detail = _includeDetails ? exception.Message : null
        };
    }

    private ErrorResponse HandlePostgresException(PostgresException exception, string traceId)
    {
        // SQLSTATE codes: https://www.postgresql.org/docs/current/errcodes-appendix.html
        var (statusCode, message, errorCode) = exception.SqlState switch
        {
            // 23503 - foreign_key_violation
            "23503" => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Dữ liệu liên quan không còn hoặc đã bị xoá.", "Related data no longer exists or has been deleted."),
                "FOREIGN_KEY_VIOLATION"
            ),

            // 23505 - unique_violation
            "23505" => (
                HttpStatusCode.BadRequest,
                Lang.Pick(
                    "Giá trị này đã có rồi, hãy dùng giá trị khác.",
                    "This value already exists. Please use a different one."),
                "UNIQUE_VIOLATION"
            ),

            // 23502 - not_null_violation
            "23502" => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Còn thiếu thông tin bắt buộc.", "Some required information is missing."),
                "NOT_NULL_VIOLATION"
            ),

            // 23P01 - exclusion_violation
            "23P01" => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Dữ liệu bị trùng với dữ liệu đã có.", "This overlaps with existing data."),
                "EXCLUSION_VIOLATION"
            ),

            // 22001 - string_data_right_truncation: người dùng nhập dài quá cột chịu được.
            // Đây là lỗi dữ liệu gửi lên, không phải sự cố máy chủ, nên phải là 400.
            "22001" => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Nội dung nhập vào quá dài. Vui lòng rút ngắn lại.", "The text is too long. Please shorten it."),
                "VALUE_TOO_LONG"
            ),

            // 23514 - check_violation
            "23514" => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Dữ liệu không hợp lệ. Vui lòng kiểm tra lại.", "Some information is invalid. Please check it again."),
                "CHECK_VIOLATION"
            ),

            // 22003 - numeric_value_out_of_range
            "22003" => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Con số quá lớn hoặc quá nhỏ.", "The number is too large or too small."),
                "NUMERIC_OUT_OF_RANGE"
            ),

            // 22021 - character_not_in_repertoire
            "22021" => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Nội dung có ký tự không đọc được.", "The text contains characters that can't be read."),
                "INVALID_ENCODING"
            ),

            // Connection errors
            "08000" or "08003" or "08006" => (
                HttpStatusCode.ServiceUnavailable,
                Lang.Pick(
                    "Máy chủ đang gián đoạn, hãy thử lại sau.",
                    "The server is temporarily unavailable. Please try again later."),
                "DB_CONNECTION_ERROR"
            ),

            // Default PostgreSQL error
            _ => (
                HttpStatusCode.InternalServerError,
                Lang.Pick("Máy chủ gặp lỗi, hãy thử lại.", "Something went wrong on the server. Please try again."),
                "DATABASE_ERROR"
            )
        };

        // Log as warning for client errors, error for server errors
        var logLevel = statusCode == HttpStatusCode.InternalServerError
            ? LogLevel.Error
            : LogLevel.Warning;

        _logger.Log(logLevel, exception, "PostgreSQL error. SQLState: {SqlState}, ErrorCode: {ErrorCode}",
            exception.SqlState, errorCode);

        return new ErrorResponse
        {
            StatusCode = (int)statusCode,
            Message = message,
            ErrorCode = errorCode,
            TraceId = traceId,
            Detail = _includeDetails ? BuildDetailMessage(exception) : null
        };
    }

    private static string BuildDetailMessage(PostgresException exception)
    {
        return $"SQLState: {exception.SqlState}, " +
               $"Severity: {exception.Severity}, " +
               $"Detail: {exception.Detail ?? "N/A"}";
    }

    private ErrorResponse HandleGeneralException(Exception exception, string traceId)
    {
        var (statusCode, message, errorCode) = exception switch
        {
            ArgumentNullException argEx => (
                HttpStatusCode.BadRequest,
                argEx.Message,
                "INVALID_ARGUMENT"
            ),

            ArgumentException argEx => (
                HttpStatusCode.BadRequest,
                argEx.Message,
                "INVALID_ARGUMENT"
            ),

            // Sai thông tin đăng nhập là 401, không phải 400: request hợp lệ, chỉ là
            // danh tính không đúng.
            InvalidCredentialsException credentialsEx => (
                HttpStatusCode.Unauthorized,
                credentialsEx.Message,
                "INVALID_CREDENTIALS"
            ),

            TooManyAttemptsException attemptsEx => (
                HttpStatusCode.TooManyRequests,
                attemptsEx.Message,
                "TOO_MANY_ATTEMPTS"
            ),

            UnauthorizedAccessException => (
                HttpStatusCode.Unauthorized,
                Lang.Pick("Bạn cần đăng nhập để làm việc này.", "Please log in to do this."),
                "UNAUTHORIZED"
            ),

            ForbiddenAccessException forbiddenEx => (
                HttpStatusCode.Forbidden,
                forbiddenEx.Message,
                "FORBIDDEN"
            ),

            EmailNotVerifiedException notVerifiedEx => (
                HttpStatusCode.Forbidden,
                notVerifiedEx.Message,
                "EMAIL_NOT_VERIFIED"
            ),

            PlanLimitReachedException planLimitEx => (
                HttpStatusCode.Forbidden,
                planLimitEx.Message,
                "PLAN_LIMIT_REACHED"
            ),

            AiConsentRequiredException consentEx => (
                HttpStatusCode.Forbidden,
                consentEx.Message,
                "AI_CONSENT_REQUIRED"
            ),

            ServiceUnavailableException unavailableEx => (
                HttpStatusCode.ServiceUnavailable,
                unavailableEx.Message,
                "SERVICE_UNAVAILABLE"
            ),

            KeyNotFoundException => (
                HttpStatusCode.NotFound,
                Lang.Pick("Không tìm thấy dữ liệu, có thể đã bị xoá.", "Not found. It may have been deleted."),
                "NOT_FOUND"
            ),

            InvalidOperationException invalidEx => (
                HttpStatusCode.BadRequest,
                invalidEx.Message,
                "INVALID_OPERATION"
            ),

            NotImplementedException => (
                HttpStatusCode.NotImplemented,
                Lang.Pick("Chức năng này chưa có.", "This feature isn't available yet."),
                "NOT_IMPLEMENTED"
            ),

            OperationCanceledException => (
                HttpStatusCode.BadRequest,
                Lang.Pick("Yêu cầu đã bị huỷ.", "The request was cancelled."),
                "REQUEST_CANCELLED"
            ),

            // Fallback for any other exception
            _ => (
                HttpStatusCode.InternalServerError,
                Lang.Pick("Máy chủ gặp lỗi, hãy thử lại sau.", "Something went wrong on the server. Please try again later."),
                "INTERNAL_ERROR"
            )
        };

        return new ErrorResponse
        {
            StatusCode = (int)statusCode,
            Message = message,
            ErrorCode = errorCode,
            TraceId = traceId,
            Detail = _includeDetails ? exception.ToString() : null
        };
    }

    private void LogException(Exception exception, ErrorResponse response)
    {
        var logMessage = "Unhandled exception. TraceId: {TraceId}, ErrorCode: {ErrorCode}, StatusCode: {StatusCode}";

        if (response.StatusCode >= 500)
        {
            _logger.LogError(exception, logMessage, response.TraceId, response.ErrorCode, response.StatusCode);
        }
        else if (response.StatusCode >= 400)
        {
            _logger.LogWarning(exception, logMessage, response.TraceId, response.ErrorCode, response.StatusCode);
        }
        else
        {
            _logger.LogError(exception, logMessage, response.TraceId, response.ErrorCode, response.StatusCode);
        }
    }
}

/// <summary>
/// Standardized error response DTO for consistent API error formatting.
/// </summary>
public class ErrorResponse
{
    /// <summary>
    /// HTTP status code (e.g., 400, 404, 500)
    /// </summary>
    public int StatusCode { get; set; }

    /// <summary>
    /// Human-readable error message
    /// </summary>
    public string Message { get; set; } = string.Empty;

    /// <summary>
    /// Machine-readable error code for client-side error handling
    /// </summary>
    public string ErrorCode { get; set; } = string.Empty;

    /// <summary>
    /// Distributed tracing ID for log correlation
    /// </summary>
    public string TraceId { get; set; } = string.Empty;

    /// <summary>
    /// Additional error details (only included in non-production environments)
    /// </summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Detail { get; set; }

    /// <summary>
    /// Timestamp when the error occurred
    /// </summary>
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Optional field-level validation errors for 400 Bad Request responses
    /// </summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Dictionary<string, string[]>? ValidationErrors { get; set; }

    /// <summary>Chỉ dùng cho DEVICE_LIMIT_REACHED — xem <see cref="ApiError.Devices"/>.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<DDD.Devices.CustomerDeviceDto>? Devices { get; set; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? MaxDevices { get; set; }
}

/// <summary>
/// Extension methods for registering the exception handling middleware.
/// </summary>
public static class ExceptionHandlingMiddlewareExtensions
{
    /// <summary>
    /// Adds the global exception handling middleware to the application pipeline.
    /// </summary>
    public static IApplicationBuilder UseExceptionHandling(this IApplicationBuilder app)
    {
        return app.UseMiddleware<ExceptionHandlingMiddleware>();
    }
}

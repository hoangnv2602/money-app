using DDD.Localization;
using System.Diagnostics;
using DDD.Common;
using DDD.HttpApi.Host.Middleware;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.AspNetCore.Mvc;

namespace DDD.HttpApi.Host.Filters;

/// <summary>
/// Wraps every controller response in the <see cref="ApiResponse"/> envelope so clients
/// always see the same shape. Controllers keep returning plain DTOs.
/// Failures raised as exceptions are wrapped by ExceptionHandlingMiddleware instead.
/// </summary>
public class ApiResponseWrapperFilter : IResultFilter
{
    public void OnResultExecuting(ResultExecutingContext context)
    {
        switch (context.Result)
        {
            case ObjectResult { Value: ApiResponse }:
                return; // already wrapped

            case ObjectResult objectResult:
                context.Result = Wrap(objectResult);
                return;

            case StatusCodeResult statusCodeResult when statusCodeResult.StatusCode >= 400:
                context.Result = WrapError(statusCodeResult.StatusCode, context);
                return;
        }
    }

    public void OnResultExecuted(ResultExecutedContext context)
    {
    }

    private static ObjectResult Wrap(ObjectResult objectResult)
    {
        var statusCode = objectResult.StatusCode ?? StatusCodes.Status200OK;

        if (statusCode >= 400)
        {
            return new ObjectResult(ApiResponse.Fail(ErrorFrom(objectResult.Value, statusCode)))
            {
                StatusCode = statusCode
            };
        }

        var (data, meta) = Unpack(objectResult.Value);

        return new ObjectResult(ApiResponse.Ok(data, meta))
        {
            StatusCode = statusCode
        };
    }

    /// <summary>
    /// Turns the body of a failed action result into an <see cref="ApiError"/>. Model binding
    /// failures arrive as ValidationProblemDetails and keep their per-field messages.
    /// </summary>
    private static ApiError ErrorFrom(object? value, int statusCode) => value switch
    {
        ValidationProblemDetails validation => new ApiError
        {
            Code = "VALIDATION_ERROR",
            Message = Lang.Pick("Dữ liệu không hợp lệ, hãy kiểm tra lại.", "Some information is invalid. Please check it again."),
            ValidationErrors = validation.Errors
        },

        ProblemDetails problem => new ApiError
        {
            Code = CodeFor(statusCode),
            // Title của ProblemDetails là câu tiếng Anh có sẵn của ASP.NET.
            Message = problem.Detail ?? DefaultMessageFor(statusCode)
        },

        string message => new ApiError
        {
            Code = CodeFor(statusCode),
            Message = message
        },

        _ => new ApiError
        {
            Code = CodeFor(statusCode),
            Message = DefaultMessageFor(statusCode)
        }
    };

    /// <summary>Splits a PagedResult&lt;T&gt; into the data payload and the paging meta.</summary>
    private static (object? data, ApiMeta? meta) Unpack(object? value)
    {
        if (value is null) return (null, null);

        var type = value.GetType();
        if (!type.IsGenericType || type.GetGenericTypeDefinition() != typeof(PagedResult<>))
            return (value, null);

        var items = type.GetProperty(nameof(PagedResult<object>.Items))!.GetValue(value);
        var meta = new ApiMeta
        {
            Page = (int)type.GetProperty(nameof(PagedResult<object>.Page))!.GetValue(value)!,
            PageSize = (int)type.GetProperty(nameof(PagedResult<object>.PageSize))!.GetValue(value)!,
            Total = (int)type.GetProperty(nameof(PagedResult<object>.Total))!.GetValue(value)!
        };

        return (items, meta);
    }

    private static ObjectResult WrapError(int statusCode, ResultExecutingContext context)
    {
        return new ObjectResult(ApiResponse.Fail(new ApiError
        {
            Code = CodeFor(statusCode),
            Message = DefaultMessageFor(statusCode),
            TraceId = Activity.Current?.Id ?? context.HttpContext.TraceIdentifier
        }))
        {
            StatusCode = statusCode
        };
    }

    private static string CodeFor(int statusCode) => statusCode switch
    {
        StatusCodes.Status400BadRequest => "BAD_REQUEST",
        StatusCodes.Status401Unauthorized => "UNAUTHORIZED",
        StatusCodes.Status403Forbidden => "FORBIDDEN",
        StatusCodes.Status404NotFound => "NOT_FOUND",
        StatusCodes.Status409Conflict => "CONFLICT",
        _ => "ERROR"
    };

    private static string DefaultMessageFor(int statusCode) => statusCode switch
    {
        StatusCodes.Status400BadRequest => Lang.Pick("Yêu cầu không hợp lệ.", "Invalid request."),
        StatusCodes.Status401Unauthorized => Lang.Pick("Bạn cần đăng nhập để tiếp tục.", "Please log in to continue."),
        StatusCodes.Status403Forbidden => Lang.Pick("Bạn không có quyền xem mục này.", "You don't have permission to view this."),
        StatusCodes.Status404NotFound => Lang.Pick(
            "Không tìm thấy dữ liệu, có thể đã bị xoá.",
            "Not found. It may have been deleted."),
        StatusCodes.Status409Conflict => Lang.Pick(
            "Dữ liệu vừa thay đổi, hãy tải lại rồi thử lại.",
            "This data has just changed. Please reload and try again."),
        _ => Lang.Pick("Chưa thực hiện được yêu cầu, hãy thử lại.", "Couldn't complete the request. Please try again.")
    };
}

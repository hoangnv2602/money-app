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
            Message = validation.Title ?? "One or more validation errors occurred.",
            ValidationErrors = validation.Errors
        },

        ProblemDetails problem => new ApiError
        {
            Code = CodeFor(statusCode),
            Message = problem.Detail ?? problem.Title ?? DefaultMessageFor(statusCode)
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
        StatusCodes.Status400BadRequest => "The request is not valid.",
        StatusCodes.Status401Unauthorized => "Authentication is required.",
        StatusCodes.Status403Forbidden => "You do not have access to this resource.",
        StatusCodes.Status404NotFound => "The requested resource was not found.",
        StatusCodes.Status409Conflict => "The request conflicts with the current state.",
        _ => "The request could not be completed."
    };
}

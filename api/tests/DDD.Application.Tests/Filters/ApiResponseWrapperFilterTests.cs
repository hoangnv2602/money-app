using DDD.Application.Contracts.Common;
using DDD.HttpApi.Host.Filters;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Abstractions;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.AspNetCore.Routing;

namespace DDD.Application.Tests.Filters;

public class ApiResponseWrapperFilterTests
{
    private static ApiResponse Run(IActionResult result)
    {
        var context = new ResultExecutingContext(
            new ActionContext(new DefaultHttpContext(), new RouteData(), new ActionDescriptor()),
            [],
            result,
            controller: new object());

        new ApiResponseWrapperFilter().OnResultExecuting(context);

        var wrapped = Assert.IsAssignableFrom<ObjectResult>(context.Result);
        return Assert.IsType<ApiResponse>(wrapped.Value);
    }

    private record SampleDto(Guid Id, string Name);

    [Fact]
    public void Wraps_a_plain_dto_as_a_success_envelope()
    {
        var dto = new SampleDto(Guid.NewGuid(), "Ví chính");

        var response = Run(new OkObjectResult(dto));

        Assert.True(response.Success);
        Assert.Same(dto, response.Data);
        Assert.Null(response.Error);
        Assert.Null(response.Meta);
    }

    [Fact]
    public void Lifts_a_paged_result_into_data_and_meta()
    {
        var page = new PagedResult<SampleDto>(
            [new SampleDto(Guid.NewGuid(), "A"), new SampleDto(Guid.NewGuid(), "B")],
            page: 2, pageSize: 10, total: 35);

        var response = Run(new OkObjectResult(page));

        Assert.True(response.Success);
        var items = Assert.IsAssignableFrom<IReadOnlyList<SampleDto>>(response.Data);
        Assert.Equal(2, items.Count);

        Assert.NotNull(response.Meta);
        Assert.Equal(2, response.Meta!.Page);
        Assert.Equal(10, response.Meta.PageSize);
        Assert.Equal(35, response.Meta.Total);
        Assert.Equal(4, response.Meta.TotalPages);
    }

    [Fact]
    public void Turns_a_bare_not_found_into_an_error_envelope()
    {
        var response = Run(new NotFoundResult());

        Assert.False(response.Success);
        Assert.Null(response.Data);
        Assert.Equal("NOT_FOUND", response.Error!.Code);
    }

    [Fact]
    public void Keeps_field_level_messages_for_validation_failures()
    {
        var modelState = new ModelStateDictionary();
        modelState.AddModelError("Email", "Email là bắt buộc");

        var response = Run(new BadRequestObjectResult(new ValidationProblemDetails(modelState)));

        Assert.False(response.Success);
        Assert.Equal("VALIDATION_ERROR", response.Error!.Code);
        Assert.Equal(["Email là bắt buộc"], response.Error.ValidationErrors!["Email"]);
    }

    [Fact]
    public void Leaves_an_already_wrapped_response_alone()
    {
        var alreadyWrapped = ApiResponse.Ok("payload");

        var response = Run(new OkObjectResult(alreadyWrapped));

        Assert.Same(alreadyWrapped, response);
    }
}

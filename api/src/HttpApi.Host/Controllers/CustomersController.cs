using Api.Src.Application.Customer.DTOs;
using Api.Src.Application.Customer.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/customers")]
[Authorize]
[RequirePermission("users.view")]
public class CustomersController : ControllerBase
{
    private readonly ICustomerService _customerService;

    public CustomersController(ICustomerService customerService)
    {
        _customerService = customerService;
    }

    /// <summary>
    /// Get all customers with pagination
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<CustomerPagedResult>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(
        [FromQuery] int page = 1, 
        [FromQuery] int pageSize = 10, 
        [FromQuery] string? search = null,
        CancellationToken ct = default)
    {
        var result = await _customerService.GetAllAsync(page, pageSize, search, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<CustomerPagedResult>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Get customer by ID
    /// </summary>
    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<CustomerDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _customerService.GetByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<CustomerDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Create new customer (admin action)
    /// </summary>
    [HttpPost]
    [RequirePermission("users.create")]
    [ProducesResponseType(typeof(ApiResponse<CustomerDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateCustomerRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _customerService.CreateAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<CustomerDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Update customer
    /// </summary>
    [HttpPut("{id}")]
    [RequirePermission("users.edit")]
    [ProducesResponseType(typeof(ApiResponse<CustomerDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateCustomerRequest request, CancellationToken ct)
    {
        var result = await _customerService.UpdateAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<CustomerDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Delete customer (soft delete)
    /// </summary>
    [HttpDelete("{id}")]
    [RequirePermission("users.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _customerService.DeleteAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    /// <summary>
    /// Set customer active status
    /// </summary>
    [HttpPut("{id}/active")]
    [RequirePermission("users.edit")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> SetActive(int id, [FromBody] CustomerSetActiveRequest request, CancellationToken ct)
    {
        var result = await _customerService.SetActiveAsync(id, request.IsActive, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}

public class CustomerSetActiveRequest
{
    public bool IsActive { get; set; }
}
using DDD.Authorization;
using DDD.Common;
using DDD.Permissions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Customers;

[ApiController]
[Route("api/customers")]
[Authorize]
public class CustomerController : ControllerBase
{
    private readonly ICustomerService _customerService;

    public CustomerController(ICustomerService customerService)
    {
        _customerService = customerService;
    }

    [HttpGet]
    [RequirePermission(PermissionDefinitions.Customers.View)]
    public async Task<ActionResult<PagedResult<CustomerDto>>> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10,
        [FromQuery] string? search = null,
        [FromQuery] string? status = null)
    {
        var customers = await _customerService.GetAllAsync(page, pageSize, search, status);
        var total = await _customerService.GetTotalCountAsync(search, status);
        return Ok(new PagedResult<CustomerDto>(customers, page, pageSize, total));
    }

    [HttpGet("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Customers.View)]
    public async Task<ActionResult<CustomerDto>> GetById(Guid id)
    {
        var customer = await _customerService.GetByIdAsync(id);
        if (customer == null) return NotFound();
        return Ok(customer);
    }

    [HttpPost]
    [RequirePermission(PermissionDefinitions.Customers.Create)]
    public async Task<ActionResult<CustomerDto>> Create([FromBody] CreateCustomerRequest request)
    {
        var customer = await _customerService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = customer.Id }, customer);
    }

    [HttpPut("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Customers.Update)]
    public async Task<ActionResult<CustomerDto>> Update(Guid id, [FromBody] UpdateCustomerRequest request)
    {
        try
        {
            var customer = await _customerService.UpdateAsync(id, request);
            return Ok(customer);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpPut("{id:guid}/status")]
    [RequirePermission(PermissionDefinitions.Customers.Update)]
    public async Task<ActionResult<CustomerDto>> SetStatus(Guid id, [FromBody] SetCustomerStatusRequest request) =>
        Ok(await _customerService.SetActiveAsync(id, request.IsActive));

    [HttpDelete("{id:guid}")]
    [RequirePermission(PermissionDefinitions.Customers.Delete)]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _customerService.DeleteAsync(id);
        return NoContent();
    }
}

namespace Api.Src.Application.Customer.DTOs;

public class CustomerPagedResult
{
    public IEnumerable<CustomerListDto> Customers { get; set; } = Enumerable.Empty<CustomerListDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}

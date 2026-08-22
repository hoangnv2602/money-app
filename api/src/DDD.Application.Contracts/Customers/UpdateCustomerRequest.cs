namespace DDD.Customers;

public class UpdateCustomerRequest
{
    public string? FullName { get; set; }
    public string? PhoneNumber { get; set; }
    public string? AvatarUrl { get; set; }
    public string? Address { get; set; }
    public DateTime? DateOfBirth { get; set; }
}

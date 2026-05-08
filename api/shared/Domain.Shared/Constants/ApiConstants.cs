namespace Api.Shared.Domain.Shared;

public static class ApiConstants
{
    public const string ApiVersion = "v1";
    public const string DateFormat = "yyyy-MM-dd";
    public const string DateTimeFormat = "yyyy-MM-dd HH:mm:ss";
    
    public static class Errors
    {
        public const string Unauthorized = "Unauthorized";
        public const string Forbidden = "Forbidden";
        public const string NotFound = "Resource not found";
        public const string BadRequest = "Bad request";
        public const string InternalError = "Internal server error";
        public const string ValidationError = "Validation failed";
        public const string DuplicateEmail = "Email already exists";
        public const string InvalidCredentials = "Invalid email or password";
        public const string TokenExpired = "Token has expired";
        public const string InvalidToken = "Invalid token";
    }
    
    public static class Validation
    {
        public const int MinPasswordLength = 8;
        public const int MaxEmailLength = 256;
        public const int MaxNameLength = 100;
        public const int MaxPhoneLength = 20;
    }
    
    public static class Currency
    {
        public const string VND = "VND";
        public const string USD = "USD";
        public const string Default = VND;
    }
}

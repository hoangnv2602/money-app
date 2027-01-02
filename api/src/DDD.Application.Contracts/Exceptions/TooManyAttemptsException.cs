namespace DDD.Exceptions;

/// <summary>Đăng nhập sai quá nhiều lần. Trả 429, không phải 401: nhập đúng lúc này cũng chưa được vào.</summary>
public class TooManyAttemptsException(string message) : Exception(message);

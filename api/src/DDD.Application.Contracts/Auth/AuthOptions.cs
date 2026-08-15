namespace DDD.Application.Contracts.Auth;

/// <summary>
/// Token lifetimes, bound from the "JWT" configuration section.
/// </summary>
public class AuthOptions
{
    public const string SectionName = "JWT";

    public int AccessTokenLifetimeMinutes { get; set; } = 60;

    public int RefreshTokenLifetimeDays { get; set; } = 7;
}

using DDD.Abstractions.Infrastructure;
using DDD.Localization;
using Google.Apis.Auth;

namespace DDD.Infrastructure.Auth;

public class GoogleAuthVerifier : IGoogleAuthVerifier
{
    private readonly GoogleAuthOptions _options;

    public GoogleAuthVerifier(GoogleAuthOptions options)
    {
        _options = options;
    }

    public async Task<GoogleAuthPayload> VerifyAsync(string idToken, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(_options.ClientId))
            throw new InvalidOperationException("Chưa cấu hình Google:ClientId trên server.");

        GoogleJsonWebSignature.Payload payload;
        try
        {
            payload = await GoogleJsonWebSignature.ValidateAsync(idToken, new GoogleJsonWebSignature.ValidationSettings
            {
                Audience = [_options.ClientId]
            });
        }
        catch (InvalidJwtException ex)
        {
            throw new InvalidOperationException(Lang.Pick(
                "Token Google không hợp lệ hoặc đã hết hạn.",
                "The Google token is invalid or has expired."), ex);
        }

        return new GoogleAuthPayload(payload.Subject, payload.Email, payload.EmailVerified, payload.Name);
    }
}

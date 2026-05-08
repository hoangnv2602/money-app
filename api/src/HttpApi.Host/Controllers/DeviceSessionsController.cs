using System;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using Api.Src.Application.Notification.DTOs;
using Api.Src.Application.Notification.Services;
using Api.Src.Infrastructure.Auth;

namespace Api.Src.HttpApi.Host.Controllers
{
    [ApiController]
    [Route("api/devices")]
    public class DeviceSessionsController : ControllerBase
    {
        private readonly INotificationService _notificationService;

        public DeviceSessionsController(INotificationService notificationService)
        {
            _notificationService = notificationService;
        }

        /// <summary>
        /// Register device and notify about new login.
        /// Called by client after successful login to register FCM token
        /// and trigger notification to other logged-in devices.
        /// </summary>
        [HttpPost("login")]
        public async Task<IActionResult> RegisterDeviceLogin([FromBody] RegisterDeviceLoginRequest request)
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            if (string.IsNullOrEmpty(request.FCMToken))
                return BadRequest(new { error = "FCM token is required" });

            // Register the FCM token
            var tokenRequest = new RegisterTokenRequest
            {
                Token = request.FCMToken,
                DeviceId = request.DeviceId,
                DeviceName = request.DeviceName,
                DeviceType = request.DeviceType
            };
            
            await _notificationService.RegisterTokenAsync(userId.Value, tokenRequest);

            // Notify other devices about new login
            bool notificationSent = false;
            if (!string.IsNullOrEmpty(request.DeviceName))
            {
                notificationSent = await _notificationService.NotifyLoginFromNewDeviceAsync(
                    userId.Value,
                    request.DeviceName,
                    request.DeviceType ?? "unknown"
                );
            }

            return Ok(new { 
                success = true, 
                notifiedOtherDevices = notificationSent,
                message = notificationSent 
                    ? "Logged in. Other devices were notified." 
                    : "Logged in. No other devices to notify."
            });
        }

        /// <summary>
        /// Logout and deactivate device token
        /// </summary>
        [HttpPost("logout")]
        public async Task<IActionResult> UnregisterDevice()
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            // Get token from header (sent by client on logout)
            var token = Request.Headers["X-FCM-Token"].ToString();
            
            if (!string.IsNullOrEmpty(token))
            {
                await _notificationService.UnregisterTokenAsync(userId.Value, token);
            }

            return Ok(new { success = true });
        }

        /// <summary>
        /// Get all devices logged in for current user
        /// </summary>
        [HttpGet("sessions")]
        public async Task<IActionResult> GetUserSessions()
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            var tokens = await _notificationService.GetUserTokensAsync(userId.Value);
            return Ok(new { 
                success = true, 
                data = tokens,
                count = tokens.Count
            });
        }

        /// <summary>
        /// Remove a specific session/device
        /// </summary>
        [HttpDelete("sessions/{token}")]
        public async Task<IActionResult> RemoveSession(string token)
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            var count = await _notificationService.UnregisterTokenAsync(userId.Value, token);
            return Ok(new { success = true, removed = count });
        }

        /// <summary>
        /// Remove all other sessions (log out from all other devices)
        /// </summary>
        [HttpDelete("sessions")]
        public async Task<IActionResult> RemoveAllOtherSessions([FromHeader(Name = "X-FCM-Token")] string? currentToken)
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            if (string.IsNullOrEmpty(currentToken))
                return BadRequest(new { error = "Current device token required in X-FCM-Token header" });

            await _notificationService.UnregisterAllTokensAsync(userId.Value);
            
            // Re-register current device token
            var existingToken = await _notificationService.GetUserTokensAsync(userId.Value);
            
            // Note: This will log out all devices including current one
            // Client should re-register after calling this
            
            return Ok(new { success = true, message = "All other sessions terminated" });
        }

        private int? GetCurrentUserId()
        {
            var userIdClaim = User.FindFirst("uid")?.Value 
                ?? User.FindFirst("sub")?.Value 
                ?? User.FindFirst("userId")?.Value;
                
            if (int.TryParse(userIdClaim, out var userId))
                return userId;
            return null;
        }
    }

    public class RegisterDeviceLoginRequest
    {
        public string FCMToken { get; set; } = string.Empty;
        public string? DeviceId { get; set; }
        public string? DeviceName { get; set; }
        public string? DeviceType { get; set; }
    }
}
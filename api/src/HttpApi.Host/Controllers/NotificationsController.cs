using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using Api.Src.Application.Notification.DTOs;
using Api.Src.Application.Notification.Services;
using Api.Src.Infrastructure.Auth;

namespace Api.Src.HttpApi.Host.Controllers
{
    [ApiController]
    [Route("api/notifications")]
    public class NotificationsController : ControllerBase
    {
        private readonly INotificationService _notificationService;

        public NotificationsController(INotificationService notificationService)
        {
            _notificationService = notificationService;
        }

        /// <summary>
        /// Register a FCM token for push notifications
        /// </summary>
        [HttpPost("token")]
        [RequirePermission("notifications.create")]
        public async Task<IActionResult> RegisterToken([FromBody] RegisterTokenRequest request)
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            if (string.IsNullOrEmpty(request.Token))
                return BadRequest(new { error = "Token is required" });

            var result = await _notificationService.RegisterTokenAsync(userId.Value, request);
            return Ok(new { success = true, data = result });
        }

        /// <summary>
        /// Unregister a FCM token
        /// </summary>
        [HttpDelete("token/{token}")]
        [RequirePermission("notifications.delete")]
        public async Task<IActionResult> UnregisterToken(string token)
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            var count = await _notificationService.UnregisterTokenAsync(userId.Value, token);
            return Ok(new { success = true, deactivated = count });
        }

        /// <summary>
        /// Get all registered tokens for current user
        /// </summary>
        [HttpGet("tokens")]
        [RequirePermission("notifications.view")]
        public async Task<IActionResult> GetTokens()
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            var tokens = await _notificationService.GetUserTokensAsync(userId.Value);
            return Ok(new { success = true, data = tokens });
        }

        /// <summary>
        /// Send notification to current user
        /// </summary>
        [HttpPost("send")]
        [RequirePermission("notifications.send")]
        public async Task<IActionResult> SendNotification([FromBody] SendNotificationRequest request)
        {
            var userId = GetCurrentUserId();
            if (userId == null)
                return Unauthorized();

            var count = await _notificationService.SendNotificationToUserAsync(userId.Value, request);
            return Ok(new { success = true, delivered = count });
        }

        /// <summary>
        /// Send notification to a specific user (admin only)
        /// </summary>
        [HttpPost("send/{targetUserId}")]
        [RequirePermission("notifications.send")]
        public async Task<IActionResult> SendNotificationToUser(int targetUserId, [FromBody] SendNotificationRequest request)
        {
            var count = await _notificationService.SendNotificationToUserAsync(targetUserId, request);
            return Ok(new { success = true, delivered = count });
        }

        private int? GetCurrentUserId()
        {
            var userIdClaim = User.FindFirst("uid")?.Value;
            if (int.TryParse(userIdClaim, out var userId))
                return userId;
            return null;
        }
    }
}
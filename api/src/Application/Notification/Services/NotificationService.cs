using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using Api.Src.Application.Notification.DTOs;
using Api.Src.Domain.Entities;
using Api.Src.Domain.Interfaces.Repositories;
using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;

namespace Api.Src.Application.Notification.Services
{
    public interface INotificationService
    {
        Task<FCMTokenDto> RegisterTokenAsync(int userId, RegisterTokenRequest request);
        Task<int> UnregisterTokenAsync(int userId, string token);
        Task<int> UnregisterAllTokensAsync(int userId);
        Task<List<FCMTokenDto>> GetUserTokensAsync(int userId);
        Task<int> SendNotificationToUserAsync(int userId, SendNotificationRequest request);
        Task<int> SendNotificationToAllUserDevicesAsync(int userId, string title, string body, Dictionary<string, string>? data = null);
        Task<bool> NotifyLoginFromNewDeviceAsync(int userId, string deviceName, string deviceType);
    }

    public class NotificationService : INotificationService
    {
        private readonly IDeviceTokenRepository _deviceTokenRepository;
        private FirebaseMessaging? _firebaseMessaging;
        private bool _isFirebaseInitialized = false;

        public NotificationService(IDeviceTokenRepository deviceTokenRepository)
        {
            _deviceTokenRepository = deviceTokenRepository;
            
            // Initialize Firebase if credentials are available
            try
            {
                var credentialsPath = Environment.GetEnvironmentVariable("FIREBASE_CREDENTIALS_PATH");
                if (!string.IsNullOrEmpty(credentialsPath) && System.IO.File.Exists(credentialsPath))
                {
                    var cred = GoogleCredential.FromFile(credentialsPath);
                    FirebaseApp.Create(new AppOptions
                    {
                        Credential = cred
                    });
                    _firebaseMessaging = FirebaseMessaging.DefaultInstance;
                    _isFirebaseInitialized = true;
                }
                else
                {
                    var defaultPath = System.IO.Path.Combine(AppContext.BaseDirectory, "firebase-credentials.json");
                    if (System.IO.File.Exists(defaultPath))
                    {
                        var cred = GoogleCredential.FromFile(defaultPath);
                        FirebaseApp.Create(new AppOptions
                        {
                            Credential = cred
                        });
                        _firebaseMessaging = FirebaseMessaging.DefaultInstance;
                        _isFirebaseInitialized = true;
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Firebase initialization failed: {ex.Message}");
                _isFirebaseInitialized = false;
            }
        }

        public async Task<FCMTokenDto> RegisterTokenAsync(int userId, RegisterTokenRequest request)
        {
            var existingToken = await _deviceTokenRepository.GetByUserIdAndTokenAsync(userId, request.Token);
            
            if (existingToken != null)
            {
                existingToken.IsActive = true;
                existingToken.LastUsedAt = DateTime.UtcNow;
                if (!string.IsNullOrEmpty(request.DeviceName))
                    existingToken.DeviceName = request.DeviceName;
                if (!string.IsNullOrEmpty(request.DeviceType))
                    existingToken.DeviceType = request.DeviceType;
                
                await _deviceTokenRepository.UpdateAsync(existingToken);
                
                return MapToDto(existingToken);
            }
            
            var deviceToken = new DeviceToken
            {
                UserId = userId,
                Token = request.Token,
                DeviceId = request.DeviceId,
                DeviceName = request.DeviceName,
                DeviceType = request.DeviceType,
                IsActive = true,
                LastUsedAt = DateTime.UtcNow
            };
            
            await _deviceTokenRepository.InsertAsync(deviceToken);
            
            return MapToDto(deviceToken);
        }

        public async Task<int> UnregisterTokenAsync(int userId, string token)
        {
            return await _deviceTokenRepository.DeactivateTokenAsync(userId, token);
        }

        public async Task<int> UnregisterAllTokensAsync(int userId)
        {
            return await _deviceTokenRepository.DeactivateAllUserTokensAsync(userId);
        }

        public async Task<List<FCMTokenDto>> GetUserTokensAsync(int userId)
        {
            var tokens = await _deviceTokenRepository.GetActiveTokensByUserIdAsync(userId);
            return tokens.ConvertAll(MapToDto);
        }

        public async Task<int> SendNotificationToUserAsync(int userId, SendNotificationRequest request)
        {
            if (!_isFirebaseInitialized || _firebaseMessaging == null)
            {
                Console.WriteLine("Firebase not initialized. Skipping notification.");
                return 0;
            }
            
            var tokens = await _deviceTokenRepository.GetActiveTokensByUserIdAsync(userId);
            if (tokens.Count == 0)
                return 0;
            
            var message = new MulticastMessage
            {
                Notification = new FirebaseAdmin.Messaging.Notification
                {
                    Title = request.Title,
                    Body = request.Body
                },
                Data = !string.IsNullOrEmpty(request.Data) 
                    ? System.Text.Json.JsonSerializer.Deserialize<Dictionary<string, string>>(request.Data)
                    : null,
                Tokens = tokens.ConvertAll(t => t.Token)
            };
            
            var result = await _firebaseMessaging.SendEachForMulticastAsync(message);
            return result.SuccessCount;
        }

        public async Task<int> SendNotificationToAllUserDevicesAsync(
            int userId, 
            string title, 
            string body, 
            Dictionary<string, string>? data = null)
        {
            var request = new SendNotificationRequest
            {
                Title = title,
                Body = body
            };
            
            if (data != null)
            {
                request.Data = System.Text.Json.JsonSerializer.Serialize(data);
            }
            
            return await SendNotificationToUserAsync(userId, request);
        }

        public async Task<bool> NotifyLoginFromNewDeviceAsync(int userId, string deviceName, string deviceType)
        {
            if (!_isFirebaseInitialized || _firebaseMessaging == null)
            {
                Console.WriteLine("Firebase not initialized. Skipping new device notification.");
                return false;
            }
            
            var existingTokens = await _deviceTokenRepository.GetActiveTokensByUserIdAsync(userId);
            
            if (existingTokens.Count == 0)
                return false;
            
            var message = new MulticastMessage
            {
                Notification = new FirebaseAdmin.Messaging.Notification
                {
                    Title = "⚠️ Đăng nhập từ thiết bị mới",
                    Body = $"Tài khoản của bạn vừa được đăng nhập trên thiết bị mới: {deviceName}"
                },
                Data = new Dictionary<string, string>
                {
                    { "type", "new_login" },
                    { "deviceName", deviceName },
                    { "deviceType", deviceType },
                    { "timestamp", DateTime.UtcNow.ToString("o") }
                },
                Tokens = existingTokens.ConvertAll(t => t.Token)
            };
            
            try
            {
                var result = await _firebaseMessaging.SendEachForMulticastAsync(message);
                return result.SuccessCount > 0;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Failed to send new device notification: {ex.Message}");
                return false;
            }
        }

        private static FCMTokenDto MapToDto(DeviceToken token)
        {
            return new FCMTokenDto
            {
                Id = token.Id,
                UserId = token.UserId,
                Token = token.Token,
                DeviceId = token.DeviceId,
                DeviceName = token.DeviceName,
                DeviceType = token.DeviceType,
                IsActive = token.IsActive,
                LastUsedAt = token.LastUsedAt,
                CreatedAt = token.CreationTime
            };
        }
    }
}

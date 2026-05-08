using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities
{
    [Table("DeviceTokens")]
    public class DeviceToken : BaseEntity
    {
        [Required]
        public int UserId { get; set; }
        
        [Required]
        [MaxLength(500)]
        public string Token { get; set; } = string.Empty;
        
        [MaxLength(100)]
        public string? DeviceId { get; set; }
        
        [MaxLength(100)]
        public string? DeviceName { get; set; }
        
        [MaxLength(50)]
        public string? DeviceType { get; set; } // ios, android, web
        
        public bool IsActive { get; set; } = true;
        
        public DateTime? LastUsedAt { get; set; }
        
        // Navigation to User - using foreign key but no navigation property to avoid circular reference
    }
}

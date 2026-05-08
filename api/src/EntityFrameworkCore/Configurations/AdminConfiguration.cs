using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class AdminConfiguration : IEntityTypeConfiguration<Admin>
{
    public void Configure(EntityTypeBuilder<Admin> builder)
    {
        builder.ToTable("Admins");

        builder.HasKey(a => a.Id);
        
        builder.Property(a => a.Email)
            .IsRequired()
            .HasMaxLength(256);
            
        builder.Property(a => a.PasswordHash)
            .IsRequired();
            
        builder.Property(a => a.FullName)
            .HasMaxLength(100);
            
        builder.Property(a => a.AvatarUrl)
            .HasMaxLength(500);
            
        builder.Property(a => a.PhoneNumber)
            .HasMaxLength(20);
            
        builder.Property(a => a.IsEmailVerified)
            .HasDefaultValue(false);
            
        builder.Property(a => a.IsActive)
            .HasDefaultValue(true);

        builder.HasIndex(a => a.Email)
            .IsUnique();
            
        builder.HasIndex(a => a.PhoneNumber);
    }
}

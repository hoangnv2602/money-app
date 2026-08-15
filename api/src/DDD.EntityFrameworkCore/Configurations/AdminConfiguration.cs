using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class AdminConfiguration : EntityConfigurationBase<Admin>
{
    public override void ConfigureEntity(EntityTypeBuilder<Admin> builder)
    {
        builder.ToTable("Admins");

        builder.Property(e => e.Email).IsRequired().HasMaxLength(255);
        builder.Property(e => e.PasswordHash).IsRequired().HasMaxLength(255);
        builder.Property(e => e.FullName).IsRequired().HasMaxLength(100);
        builder.Property(e => e.PhoneNumber).HasMaxLength(20);
        builder.Property(e => e.AvatarUrl).HasMaxLength(255);

        builder.HasOne(e => e.Role)
            .WithMany(r => r.Admins)
            .HasForeignKey(e => e.RoleId)
            .IsRequired(false)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(e => e.Email).IsUnique();
    }
}
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class RefreshTokenConfiguration : IEntityTypeConfiguration<RefreshToken>
{
    public void Configure(EntityTypeBuilder<RefreshToken> builder)
    {
        builder.ToTable("RefreshTokens");

        builder.HasKey(r => r.Id);
        
        builder.Property(r => r.Token)
            .IsRequired()
            .HasMaxLength(500);
            
        builder.Property(r => r.RevokedByIp)
            .HasMaxLength(50);
            
        builder.Property(r => r.ReplacedByToken)
            .HasMaxLength(500);

        builder.HasOne(r => r.Admin)
            .WithMany()
            .HasForeignKey(r => r.AdminId)
            .OnDelete(DeleteBehavior.Cascade);
            
        builder.HasIndex(r => r.Token)
            .IsUnique();
            
        builder.HasIndex(r => r.AdminId);
    }
}
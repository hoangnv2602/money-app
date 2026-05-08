using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class CustomerConfiguration : IEntityTypeConfiguration<Customer>
{
    public void Configure(EntityTypeBuilder<Customer> builder)
    {
        builder.ToTable("Customers");

        builder.HasKey(c => c.Id);
        
        builder.Property(c => c.Email)
            .IsRequired()
            .HasMaxLength(256);
            
        builder.Property(c => c.PhoneNumber)
            .HasMaxLength(20);
            
        builder.Property(c => c.FullName)
            .IsRequired()
            .HasMaxLength(100);
            
        builder.Property(c => c.AvatarUrl)
            .HasMaxLength(500);
            
        builder.Property(c => c.NationalId)
            .HasMaxLength(20);
            
        builder.Property(c => c.PasswordHash)
            .HasMaxLength(500);
            
        builder.Property(c => c.EmailVerificationToken)
            .HasMaxLength(100);

        // Indexes
        builder.HasIndex(c => c.Email)
            .IsUnique();
            
        builder.HasIndex(c => c.PhoneNumber)
            .HasFilter("\"PhoneNumber\" IS NOT NULL");
    }
}
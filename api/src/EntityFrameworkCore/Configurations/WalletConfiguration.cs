using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class WalletConfiguration : IEntityTypeConfiguration<Wallet>
{
    public void Configure(EntityTypeBuilder<Wallet> builder)
    {
        builder.ToTable("Wallets");

        builder.HasKey(w => w.Id);
        
        builder.Property(w => w.Name)
            .IsRequired()
            .HasMaxLength(100);
            
        builder.Property(w => w.Balance)
            .HasColumnType("decimal(18,2)");
            
        builder.Property(w => w.Currency)
            .IsRequired()
            .HasMaxLength(3)
            .HasDefaultValue("VND");
            
        builder.Property(w => w.IconUrl)
            .HasMaxLength(500);
            
        builder.Property(w => w.Color)
            .HasMaxLength(7);

        builder.HasOne(w => w.Customer)
            .WithMany(c => c.Wallets)
            .HasForeignKey(w => w.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);
            
        builder.HasIndex(w => w.CustomerId);
    }
}
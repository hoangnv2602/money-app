using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.BankLinks;

public class BankLinkConfiguration : IEntityTypeConfiguration<BankLink>
{
    public void Configure(EntityTypeBuilder<BankLink> builder)
    {
        builder.ToTable("BankLinks");
        builder.Property(e => e.KeyHash).IsRequired().HasMaxLength(64);
        builder.HasIndex(e => e.KeyHash).IsUnique();
        builder.HasIndex(e => e.WalletId).IsUnique();
        builder.HasOne(e => e.Wallet).WithMany().HasForeignKey(e => e.WalletId).OnDelete(DeleteBehavior.Cascade);
    }
}

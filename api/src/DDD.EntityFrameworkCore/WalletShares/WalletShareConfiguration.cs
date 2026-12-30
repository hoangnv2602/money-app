using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.WalletShares;

public class WalletShareConfiguration : IEntityTypeConfiguration<WalletShare>
{
    public void Configure(EntityTypeBuilder<WalletShare> builder)
    {
        builder.ToTable("WalletShares");

        builder.Property(e => e.InvitedEmail).IsRequired().HasMaxLength(255);
        builder.Property(e => e.Permission).HasConversion<int>();

        builder.HasOne(e => e.Wallet)
            .WithMany()
            .HasForeignKey(e => e.WalletId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(e => e.Customer)
            .WithMany()
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        // Mời hai lần cùng một email thì chỉ có một quyền, không phải hai quyền khác nhau.
        builder.HasIndex(e => new { e.WalletId, e.InvitedEmail }).IsUnique();

        builder.HasIndex(e => e.InvitedEmail);
        builder.HasIndex(e => new { e.CustomerId, e.WalletId });
    }
}

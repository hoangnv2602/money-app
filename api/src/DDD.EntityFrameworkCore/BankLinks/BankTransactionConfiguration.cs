using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.BankLinks;

public class BankTransactionConfiguration : IEntityTypeConfiguration<BankTransaction>
{
    public void Configure(EntityTypeBuilder<BankTransaction> builder)
    {
        builder.ToTable("BankTransactions");
        builder.Property(e => e.ExternalId).IsRequired().HasMaxLength(64);
        builder.Property(e => e.BankName).HasMaxLength(100);
        builder.Property(e => e.Content).HasMaxLength(500);
        builder.Property(e => e.Amount).HasPrecision(18, 2);
        builder.HasIndex(e => new { e.BankLinkId, e.ExternalId }).IsUnique();
        builder.HasOne(e => e.BankLink).WithMany().HasForeignKey(e => e.BankLinkId).OnDelete(DeleteBehavior.Cascade);
    }
}

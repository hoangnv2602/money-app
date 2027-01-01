using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.Payments;

public class BankAccountConfiguration : IEntityTypeConfiguration<BankAccount>
{
    public void Configure(EntityTypeBuilder<BankAccount> builder)
    {
        builder.ToTable("BankAccounts");
        builder.Property(e => e.Id).ValueGeneratedNever();
        builder.Property(e => e.BankName).IsRequired().HasMaxLength(100);
        builder.Property(e => e.BankBin).HasMaxLength(6);
        builder.Property(e => e.AccountNumber).IsRequired().HasMaxLength(30);
        builder.Property(e => e.AccountName).IsRequired().HasMaxLength(100);
    }
}

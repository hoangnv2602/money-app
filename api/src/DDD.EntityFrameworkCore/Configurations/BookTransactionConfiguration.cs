using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class BookTransactionConfiguration : EntityConfigurationBase<BookTransaction>
{
    public override void ConfigureEntity(EntityTypeBuilder<BookTransaction> builder)
    {
        builder.ToTable("BookTransactions");

        builder.Property(e => e.Description).IsRequired().HasMaxLength(255);
        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");
        builder.Property(e => e.Note).HasMaxLength(500);
        builder.Property(e => e.Color).HasMaxLength(7);

        builder.HasOne(e => e.Book)
            .WithMany(b => b.Transactions)
            .HasForeignKey(e => e.BookId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(e => e.Wallet)
            .WithMany(w => w.Transactions)
            .HasForeignKey(e => e.WalletId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(e => e.Category)
            .WithMany(c => c.Transactions)
            .HasForeignKey(e => e.CategoryId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(e => e.RecurringRule)
            .WithMany(r => r.GeneratedTransactions)
            .HasForeignKey(e => e.RecurringRuleId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
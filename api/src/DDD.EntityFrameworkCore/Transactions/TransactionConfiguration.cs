using DDD.Categories;
using DDD.RecurringRules;
using DDD.Wallets;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Transactions;

public class TransactionConfiguration : IEntityTypeConfiguration<Transaction>
{
    public void Configure(EntityTypeBuilder<Transaction> builder)
    {
        builder.ToTable("Transactions", t =>
            t.HasCheckConstraint("CK_Transactions_Amount_Positive", "\"Amount\" > 0"));

        builder.Property(e => e.Description).IsRequired().HasMaxLength(255);
        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");
        builder.Property(e => e.Note).HasMaxLength(500);
        builder.Property(e => e.TransactionType).HasConversion<int>();
        builder.Property(e => e.PhotoIds).HasDefaultValueSql("'{}'::uuid[]");

        builder.HasOne(e => e.Wallet)
            .WithMany(w => w.Transactions)
            .HasForeignKey(e => e.WalletId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(e => e.Category)
            .WithMany(c => c.Transactions)
            .HasForeignKey(e => e.CategoryId)
            .OnDelete(DeleteBehavior.Restrict);

        // Ví ở đầu bên kia của giao dịch chuyển tiền. Không dùng cascade: xoá ví đối ứng
        // không được kéo theo vế còn lại, vế đó vẫn là giao dịch thật của ví này.
        builder.HasOne(e => e.CounterWallet)
            .WithMany()
            .HasForeignKey(e => e.CounterWalletId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(e => e.RecurringRule)
            .WithMany(r => r.GeneratedTransactions)
            .HasForeignKey(e => e.RecurringRuleId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasOne(e => e.Event)
            .WithMany()
            .HasForeignKey(e => e.EventId)
            .OnDelete(DeleteBehavior.SetNull);

        // Truy vấn nóng nhất: giao dịch của một ví trong một khoảng ngày.
        builder.HasIndex(e => new { e.WalletId, e.TransactionDate });
        builder.HasIndex(e => e.TransferGroupId);

        // Job nền hỏi mỗi phút "có gì vừa đổi, có gì vừa tới ngày" trên mọi ví cùng lúc.
        builder.HasIndex(e => e.UpdatedAt);
        builder.HasIndex(e => e.TransactionDate);

        // Chốt chặn idempotent cho job sinh giao dịch định kỳ: mỗi quy tắc chỉ sinh được
        // một giao dịch cho mỗi mốc thời gian, nên job chạy lại (retry, hai instance)
        // không nhân đôi tiền. Chỉ áp cho dòng do quy tắc sinh ra.
        builder.HasIndex(e => new { e.RecurringRuleId, e.TransactionDate })
            .IsUnique()
            .HasFilter("\"RecurringRuleId\" IS NOT NULL");
    }
}

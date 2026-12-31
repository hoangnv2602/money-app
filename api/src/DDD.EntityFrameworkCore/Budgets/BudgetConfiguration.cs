using DDD.Categories;
using DDD.Customers;
using DDD.Wallets;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Budgets;

public class BudgetConfiguration : IEntityTypeConfiguration<Budget>
{
    public void Configure(EntityTypeBuilder<Budget> builder)
    {
        builder.ToTable("Budgets", t =>
        {
            t.HasCheckConstraint("CK_Budgets_Amount_Positive", "\"Amount\" > 0");
            t.HasCheckConstraint("CK_Budgets_EndDate_After_StartDate", "\"EndDate\" >= \"StartDate\"");
        });

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Currency).IsRequired().HasMaxLength(3);
        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");
        builder.Property(e => e.ExtraCategoryIds).HasDefaultValueSql("'{}'::uuid[]");

        builder.HasOne(e => e.Customer)
            .WithMany()
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(e => e.Wallet)
            .WithMany()
            .HasForeignKey(e => e.WalletId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(e => e.Category)
            .WithMany()
            .HasForeignKey(e => e.CategoryId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(e => new { e.CustomerId, e.StartDate, e.EndDate });

        // Unique index không diễn đạt được "hai kỳ không chồng lấp" — phần đó vẫn do
        // FindOverlappingAsync lo. Index này chặn trường hợp hay gặp nhất khi có tranh chấp:
        // hai lượt chạy song song cùng sinh một kỳ, tức cùng phạm vi và cùng ngày bắt đầu.
        // CategoryId/WalletId null là giá trị có nghĩa ("tổng", "mọi ví") nên null phải
        // được coi là bằng nhau.
        builder.HasIndex(e => new { e.CustomerId, e.CategoryId, e.IsRemaining, e.WalletId, e.Currency, e.StartDate })
            .IsUnique()
            .AreNullsDistinct(false)
            .HasFilter("\"DeletedAt\" IS NULL");

        // Job nền quét ngân sách lặp lại đã hết kỳ — WHERE lọc thẳng theo các cột này.
        builder.HasIndex(e => new { e.IsRecurring, e.HasRecurredForward, e.IsActive, e.EndDate });
    }
}

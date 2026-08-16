using DDD.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Shared.EntityFrameworkCore.Base;

namespace DDD.EntityFrameworkCore.Configurations;

public class BudgetConfiguration : EntityConfigurationBase<Budget>
{
    public override void ConfigureEntity(EntityTypeBuilder<Budget> builder)
    {
        builder.ToTable("Budgets", t =>
        {
            t.HasCheckConstraint("CK_Budgets_Amount_Positive", "\"Amount\" > 0");
            t.HasCheckConstraint("CK_Budgets_Month_Range", "\"Month\" BETWEEN 1 AND 12");
        });

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Currency).IsRequired().HasMaxLength(3);
        builder.Property(e => e.Amount).HasColumnType("decimal(18,2)");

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

        builder.HasIndex(e => new { e.CustomerId, e.Year, e.Month });

        // Một người dùng chỉ có một ngân sách cho mỗi (danh mục, ví, tháng).
        // Postgres coi các NULL là khác nhau nên NullsDistinct(false) mới chặn được
        // trùng ngân sách tổng (CategoryId null) hay ngân sách mọi ví (WalletId null).
        // Lọc bản ghi đã xoá mềm ra khỏi ràng buộc: nếu không, xoá một ngân sách rồi tạo
        // lại y hệt sẽ bị chặn bởi chính cái đã xoá.
        builder.HasIndex(e => new { e.CustomerId, e.CategoryId, e.WalletId, e.Currency, e.Year, e.Month })
            .IsUnique()
            .AreNullsDistinct(false)
            .HasFilter("\"DeletedAt\" IS NULL");
    }
}

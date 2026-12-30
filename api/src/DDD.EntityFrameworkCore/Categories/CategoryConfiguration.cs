using DDD.Customers;
using DDD.Transactions;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Categories;

public class CategoryConfiguration : IEntityTypeConfiguration<Category>
{
    public void Configure(EntityTypeBuilder<Category> builder)
    {
        builder.ToTable("Categories");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Color).HasMaxLength(7);
        builder.Property(e => e.Icon).HasMaxLength(50);
        builder.Property(e => e.TransactionType).HasConversion<int>();

        builder.HasOne(e => e.CategoryGroup)
            .WithMany(e => e.Categories)
            .HasForeignKey(e => e.CategoryGroupId)
            .OnDelete(DeleteBehavior.Restrict);

        // Tự tham chiếu cho cấp cha/con. Restrict để tránh nhiều đường cascade cùng
        // trỏ vào bảng này (EF không cho phép cascade path trùng nhau).
        builder.HasOne(e => e.ParentCategory)
            .WithMany(e => e.ChildCategories)
            .HasForeignKey(e => e.ParentCategoryId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(e => e.ParentCategoryId);

        // Danh mục riêng của người dùng. Xoá tài khoản thì xoá luôn danh mục riêng;
        // danh mục hệ thống (CustomerId null) không bị ảnh hưởng.
        builder.HasOne(e => e.Customer)
            .WithMany()
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        // Lọc "danh mục hệ thống + danh mục của tôi" là truy vấn duy nhất trên bảng này.
        builder.HasIndex(e => e.CustomerId);
    }
}

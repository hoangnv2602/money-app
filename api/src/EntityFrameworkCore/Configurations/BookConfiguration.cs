using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class BookConfiguration : IEntityTypeConfiguration<Book>
{
    public void Configure(EntityTypeBuilder<Book> builder)
    {
        builder.ToTable("Books");

        builder.HasKey(b => b.Id);
        
        builder.Property(b => b.Name)
            .IsRequired()
            .HasMaxLength(100);
            
        builder.Property(b => b.Description)
            .HasMaxLength(500);
            
        builder.Property(b => b.Icon)
            .HasMaxLength(10)
            .HasDefaultValue("📚");
            
        builder.Property(b => b.Color)
            .HasMaxLength(10)
            .HasDefaultValue("#3B82F6");
            
        builder.Property(b => b.BookType)
            .IsRequired()
            .HasMaxLength(20);
            
        builder.Property(b => b.TotalSpent)
            .HasColumnType("decimal(18,2)")
            .HasDefaultValue(0);
            
        builder.Property(b => b.TotalIncome)
            .HasColumnType("decimal(18,2)")
            .HasDefaultValue(0);

        builder.HasOne(b => b.Customer)
            .WithMany()
            .HasForeignKey(b => b.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);
            
        builder.HasIndex(b => b.CustomerId);
    }
}
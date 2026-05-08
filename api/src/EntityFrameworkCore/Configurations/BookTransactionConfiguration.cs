using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class BookTransactionConfiguration : IEntityTypeConfiguration<BookTransaction>
{
    public void Configure(EntityTypeBuilder<BookTransaction> builder)
    {
        builder.ToTable("BookTransactions");

        builder.HasKey(t => t.Id);
        
        builder.Property(t => t.TransactionType)
            .IsRequired()
            .HasMaxLength(20);
            
        builder.Property(t => t.Amount)
            .HasColumnType("decimal(18,2)");
            
        builder.Property(t => t.Description)
            .HasMaxLength(500);
            
        builder.Property(t => t.Note)
            .HasMaxLength(1000);
            
        builder.Property(t => t.ReceiptUrl)
            .HasMaxLength(500);
            
        builder.Property(t => t.Status)
            .IsRequired()
            .HasMaxLength(20);

        builder.HasOne(t => t.Book)
            .WithMany()
            .HasForeignKey(t => t.BookId)
            .OnDelete(DeleteBehavior.Cascade);
            
        builder.HasOne(t => t.Category)
            .WithMany()
            .HasForeignKey(t => t.CategoryId)
            .OnDelete(DeleteBehavior.Restrict);
            
        builder.HasIndex(t => t.BookId);
        builder.HasIndex(t => t.CategoryId);
        builder.HasIndex(t => t.TransactionDate);
    }
}
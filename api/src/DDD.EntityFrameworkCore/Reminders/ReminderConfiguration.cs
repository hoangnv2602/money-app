using DDD.Customers;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Reminders;

public class ReminderConfiguration : IEntityTypeConfiguration<Reminder>
{
    public void Configure(EntityTypeBuilder<Reminder> builder)
    {
        builder.ToTable("Reminders");

        builder.Property(e => e.Title).IsRequired().HasMaxLength(100);
        builder.Property(e => e.Message).HasMaxLength(500);

        builder.Property(e => e.ReminderType).HasConversion<int>();

        builder.HasOne(e => e.Customer)
            .WithMany()
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        // Job gửi nhắc nhở quét đúng theo hai cột này.
        builder.HasIndex(e => new { e.IsSent, e.RemindAt });
    }
}

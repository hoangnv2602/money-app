using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DDD.Devices;

public class CustomerDeviceConfiguration : IEntityTypeConfiguration<CustomerDevice>
{
    public void Configure(EntityTypeBuilder<CustomerDevice> builder)
    {
        builder.ToTable("CustomerDevices");

        builder.Property(e => e.DeviceId).IsRequired().HasMaxLength(128);
        builder.Property(e => e.DeviceName).HasMaxLength(100);
        builder.Property(e => e.Platform).HasMaxLength(20);
        builder.Property(e => e.FcmToken).HasMaxLength(4096);

        builder.Ignore(e => e.IsActive);

        builder.HasOne(e => e.Customer)
            .WithMany()
            .HasForeignKey(e => e.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        // Một dòng cho mỗi cặp (khách hàng, thiết bị) — kể cả dòng đã thu hồi. Không đặt
        // filter theo RevokedAt: đăng nhập lại trên thiết bị cũ phải tìm thấy và dùng lại
        // đúng dòng đó thay vì tạo dòng thứ hai.
        builder.HasIndex(e => new { e.CustomerId, e.DeviceId }).IsUnique();

        // Đếm thiết bị đang hoạt động là truy vấn chạy ở mỗi lần đăng nhập.
        builder.HasIndex(e => new { e.CustomerId, e.RevokedAt });
    }
}

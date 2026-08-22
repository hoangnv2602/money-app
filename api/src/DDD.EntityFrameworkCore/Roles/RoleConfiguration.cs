using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Microsoft.EntityFrameworkCore;

namespace DDD.Roles;

public class RoleConfiguration : IEntityTypeConfiguration<Role>
{
    public void Configure(EntityTypeBuilder<Role> builder)
    {
        builder.ToTable("Roles");

        builder.Property(e => e.Name).IsRequired().HasMaxLength(50);
        builder.Property(e => e.Description).HasMaxLength(255);
        builder.Property(e => e.Type).IsRequired().HasMaxLength(20).HasDefaultValue(RoleType.Custom);

        // IsAllAccess là thuộc tính suy ra từ Type, không map xuống DB
        builder.Ignore(e => e.IsAllAccess);

        builder.HasIndex(e => e.Name).IsUnique();
    }
}

using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Api.Src.EntityFrameworkCore;
using Api.Src.Domain.Entities;

namespace Api.Src.EntityFrameworkCore.Configurations;

public class AdminRoleConfiguration : IEntityTypeConfiguration<AdminRole>
{
    public void Configure(EntityTypeBuilder<AdminRole> builder)
    {
        builder.ToTable("AdminRoles");

        builder.HasKey(ar => new { ar.AdminId, ar.RoleId });
        
        builder.HasOne(ar => ar.Admin)
            .WithMany(a => a.AdminRoles)
            .HasForeignKey(ar => ar.AdminId)
            .OnDelete(DeleteBehavior.Cascade);
            
        builder.HasOne(ar => ar.Role)
            .WithMany(r => r.AdminRoles)
            .HasForeignKey(ar => ar.RoleId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}

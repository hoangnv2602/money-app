using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20270101063550_CustomerTimeZone : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<string>(
            name: "TimeZone",
            table: "Customers",
            type: "character varying(64)",
            maxLength: 64,
            nullable: true);

        // App từng gửi hạn của mục tiêu thành 0 giờ Việt Nam, tức 17 giờ hôm trước theo UTC, nên bản web hiện sớm
        // một ngày. Giờ đây là ngày lịch như ngân sách: 0 giờ UTC của đúng ngày đó.
        migrationBuilder.Sql("""
            UPDATE "Wallets"
            SET "TargetDate" = date_trunc('day', "TargetDate" AT TIME ZONE 'Asia/Ho_Chi_Minh') AT TIME ZONE 'UTC'
            WHERE ("TargetDate" AT TIME ZONE 'UTC')::time <> '00:00'
            """);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(
            name: "TimeZone",
            table: "Customers");
    }
}

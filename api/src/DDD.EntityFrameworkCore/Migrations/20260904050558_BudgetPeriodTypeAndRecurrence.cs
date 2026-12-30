using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class BudgetPeriodTypeAndRecurrence : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Cột mới thêm nullable trước — bảng đã có dữ liệu, không thể ép NOT NULL
            // ngay khi chưa kịp vá giá trị từ Month/Year cũ (xem SQL UPDATE bên dưới).
            migrationBuilder.AddColumn<int>(
                name: "PeriodType",
                table: "Budgets",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "StartDate",
                table: "Budgets",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "EndDate",
                table: "Budgets",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<bool>(
                name: "IsRecurring",
                table: "Budgets",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<bool>(
                name: "HasRecurredForward",
                table: "Budgets",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            // Vá dữ liệu cũ: mọi ngân sách trước đây đều là kỳ theo tháng (PeriodType = 2 =
            // BudgetPeriodType.Month), StartDate là ngày 1 và EndDate là ngày cuối của
            // đúng (Month, Year) đã lưu. make_timestamptz(...,'UTC') tránh phụ thuộc
            // timezone của session — Postgres từ chối DateTime Kind=Unspecified ở tầng
            // ứng dụng, migration này cũng phải ra timestamptz chuẩn UTC cho khớp.
            migrationBuilder.Sql(
                """
                UPDATE "Budgets"
                SET
                    "PeriodType" = 2,
                    "StartDate" = make_timestamptz("Year", "Month", 1, 0, 0, 0, 'UTC'),
                    "EndDate" = make_timestamptz("Year", "Month", 1, 0, 0, 0, 'UTC')
                        + interval '1 month' - interval '1 day'
                """);

            migrationBuilder.AlterColumn<int>(
                name: "PeriodType",
                table: "Budgets",
                type: "integer",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer",
                oldNullable: true);

            migrationBuilder.AlterColumn<DateTime>(
                name: "StartDate",
                table: "Budgets",
                type: "timestamp with time zone",
                nullable: false,
                oldClrType: typeof(DateTime),
                oldType: "timestamp with time zone",
                oldNullable: true);

            migrationBuilder.AlterColumn<DateTime>(
                name: "EndDate",
                table: "Budgets",
                type: "timestamp with time zone",
                nullable: false,
                oldClrType: typeof(DateTime),
                oldType: "timestamp with time zone",
                oldNullable: true);

            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets");

            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_Year_Month",
                table: "Budgets");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Budgets_Month_Range",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "Month",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "Year",
                table: "Budgets");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency" });

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_StartDate_EndDate",
                table: "Budgets",
                columns: new[] { "CustomerId", "StartDate", "EndDate" });

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_IsRecurring_HasRecurredForward_IsActive_EndDate",
                table: "Budgets",
                columns: new[] { "IsRecurring", "HasRecurredForward", "IsActive", "EndDate" });

            migrationBuilder.AddCheckConstraint(
                name: "CK_Budgets_EndDate_After_StartDate",
                table: "Budgets",
                sql: "\"EndDate\" >= \"StartDate\"");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency",
                table: "Budgets");

            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_StartDate_EndDate",
                table: "Budgets");

            migrationBuilder.DropIndex(
                name: "IX_Budgets_IsRecurring_HasRecurredForward_IsActive_EndDate",
                table: "Budgets");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Budgets_EndDate_After_StartDate",
                table: "Budgets");

            migrationBuilder.AddColumn<int>(
                name: "Month",
                table: "Budgets",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "Year",
                table: "Budgets",
                type: "integer",
                nullable: true);

            migrationBuilder.Sql(
                """
                UPDATE "Budgets"
                SET
                    "Month" = EXTRACT(MONTH FROM "StartDate")::integer,
                    "Year" = EXTRACT(YEAR FROM "StartDate")::integer
                """);

            migrationBuilder.AlterColumn<int>(
                name: "Month",
                table: "Budgets",
                type: "integer",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer",
                oldNullable: true);

            migrationBuilder.AlterColumn<int>(
                name: "Year",
                table: "Budgets",
                type: "integer",
                nullable: false,
                oldClrType: typeof(int),
                oldType: "integer",
                oldNullable: true);

            migrationBuilder.DropColumn(
                name: "EndDate",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "HasRecurredForward",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "IsRecurring",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "StartDate",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "PeriodType",
                table: "Budgets");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency", "Year", "Month" },
                unique: true,
                filter: "\"DeletedAt\" IS NULL")
                .Annotation("Npgsql:NullsDistinct", false);

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "Year", "Month" });

            migrationBuilder.AddCheckConstraint(
                name: "CK_Budgets_Month_Range",
                table: "Budgets",
                sql: "\"Month\" BETWEEN 1 AND 12");
        }
    }
}

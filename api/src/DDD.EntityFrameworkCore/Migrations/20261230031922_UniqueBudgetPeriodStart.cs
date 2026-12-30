using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class UniqueBudgetPeriodStart : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Trước migration này, hai lượt xem ngân sách song song có thể sinh ra hai bản
            // ghi cho cùng một kỳ — để nguyên thì index duy nhất bên dưới không tạo được.
            // Giữ bản tạo sớm nhất, xoá mềm phần còn lại. Phải đụng cả UpdatedAt vì đồng bộ
            // chỉ kéo những bản ghi có UpdatedAt mới hơn mốc của máy.
            migrationBuilder.Sql(
                """
                UPDATE "Budgets" b
                SET "DeletedAt" = now(), "UpdatedAt" = now()
                FROM (
                    SELECT "Id", row_number() OVER (
                        PARTITION BY "CustomerId", "CategoryId", "WalletId", "Currency", "StartDate"
                        ORDER BY "CreatedAt", "Id") AS rn
                    FROM "Budgets"
                    WHERE "DeletedAt" IS NULL
                ) d
                WHERE b."Id" = d."Id" AND d.rn > 1
                """);

            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency",
                table: "Budgets");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_StartDate",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency", "StartDate" },
                unique: true,
                filter: "\"DeletedAt\" IS NULL")
                .Annotation("Npgsql:NullsDistinct", false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_StartDate",
                table: "Budgets");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency" });
        }
    }
}

using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class BudgetCurrency : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Year_Month",
                table: "Budgets");

            migrationBuilder.AddColumn<string>(
                name: "Currency",
                table: "Budgets",
                type: "character varying(3)",
                maxLength: 3,
                nullable: false,
                defaultValue: "");

            // Ngân sách đã có trước đây không mang loại tiền. Suy ra theo thứ tự: ví được
            // bó vào ngân sách -> ví mặc định của người dùng -> VND.
            migrationBuilder.Sql("""
                UPDATE "Budgets" b
                SET "Currency" = COALESCE(
                    (SELECT w."Currency" FROM "Wallets" w WHERE w."Id" = b."WalletId"),
                    (SELECT w."Currency" FROM "Wallets" w
                     WHERE w."CustomerId" = b."CustomerId" AND w."IsDefault" = true
                     LIMIT 1),
                    'VND')
                WHERE b."Currency" = '';
                """);

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency", "Year", "Month" },
                unique: true)
                .Annotation("Npgsql:NullsDistinct", false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "Currency",
                table: "Budgets");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Year", "Month" },
                unique: true)
                .Annotation("Npgsql:NullsDistinct", false);
        }
    }
}

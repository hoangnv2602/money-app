using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class SoftDeleteBudgetsCategoriesForSync : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets");

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "Categories",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "Budgets",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency", "Year", "Month" },
                unique: true,
                filter: "\"DeletedAt\" IS NULL")
                .Annotation("Npgsql:NullsDistinct", false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "Categories");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "Budgets");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency", "Year", "Month" },
                unique: true)
                .Annotation("Npgsql:NullsDistinct", false);
        }
    }
}

using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20261230102623_AddBudgetAlerts : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<int>(
            name: "AlertedLevel",
            table: "Budgets",
            type: "integer",
            nullable: false,
            defaultValue: 0);

        migrationBuilder.CreateIndex(
            name: "IX_Transactions_TransactionDate",
            table: "Transactions",
            column: "TransactionDate");

        migrationBuilder.CreateIndex(
            name: "IX_Transactions_UpdatedAt",
            table: "Transactions",
            column: "UpdatedAt");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropIndex(
            name: "IX_Transactions_TransactionDate",
            table: "Transactions");

        migrationBuilder.DropIndex(
            name: "IX_Transactions_UpdatedAt",
            table: "Transactions");

        migrationBuilder.DropColumn(
            name: "AlertedLevel",
            table: "Budgets");
    }
}

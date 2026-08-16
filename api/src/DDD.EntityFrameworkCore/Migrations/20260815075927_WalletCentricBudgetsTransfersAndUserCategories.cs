using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class WalletCentricBudgetsTransfersAndUserCategories : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Transactions_TransactionDate",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Transactions_WalletId",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Budgets_WalletId_Month_Year",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "EndDate",
                table: "Wallets");

            migrationBuilder.DropColumn(
                name: "GoalAmount",
                table: "Wallets");

            migrationBuilder.DropColumn(
                name: "Color",
                table: "Transactions");

            migrationBuilder.DropColumn(
                name: "IsRecurring",
                table: "Transactions");

            migrationBuilder.DropColumn(
                name: "SpentAmount",
                table: "Budgets");

            migrationBuilder.RenameColumn(
                name: "Balance",
                table: "Wallets",
                newName: "InitialBalance");

            migrationBuilder.AlterColumn<Guid>(
                name: "CategoryId",
                table: "Transactions",
                type: "uuid",
                nullable: true,
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<Guid>(
                name: "CounterWalletId",
                table: "Transactions",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "TransferGroupId",
                table: "Transactions",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "CustomerId",
                table: "Categories",
                type: "uuid",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "WalletId",
                table: "Budgets",
                type: "uuid",
                nullable: true,
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.AddColumn<Guid>(
                name: "CustomerId",
                table: "Budgets",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"));

            migrationBuilder.CreateIndex(
                name: "IX_Transactions_CounterWalletId",
                table: "Transactions",
                column: "CounterWalletId");

            migrationBuilder.CreateIndex(
                name: "IX_Transactions_TransferGroupId",
                table: "Transactions",
                column: "TransferGroupId");

            migrationBuilder.CreateIndex(
                name: "IX_Transactions_WalletId_TransactionDate",
                table: "Transactions",
                columns: new[] { "WalletId", "TransactionDate" });

            migrationBuilder.AddCheckConstraint(
                name: "CK_Transactions_Amount_Positive",
                table: "Transactions",
                sql: "\"Amount\" > 0");

            migrationBuilder.CreateIndex(
                name: "IX_Categories_CustomerId",
                table: "Categories",
                column: "CustomerId");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "CategoryId", "WalletId", "Year", "Month" },
                unique: true)
                .Annotation("Npgsql:NullsDistinct", false);

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_CustomerId_Year_Month",
                table: "Budgets",
                columns: new[] { "CustomerId", "Year", "Month" });

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_WalletId",
                table: "Budgets",
                column: "WalletId");

            migrationBuilder.AddCheckConstraint(
                name: "CK_Budgets_Amount_Positive",
                table: "Budgets",
                sql: "\"Amount\" > 0");

            migrationBuilder.AddCheckConstraint(
                name: "CK_Budgets_Month_Range",
                table: "Budgets",
                sql: "\"Month\" BETWEEN 1 AND 12");

            migrationBuilder.AddForeignKey(
                name: "FK_Budgets_Customers_CustomerId",
                table: "Budgets",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Categories_Customers_CustomerId",
                table: "Categories",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Transactions_Wallets_CounterWalletId",
                table: "Transactions",
                column: "CounterWalletId",
                principalTable: "Wallets",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Budgets_Customers_CustomerId",
                table: "Budgets");

            migrationBuilder.DropForeignKey(
                name: "FK_Categories_Customers_CustomerId",
                table: "Categories");

            migrationBuilder.DropForeignKey(
                name: "FK_Transactions_Wallets_CounterWalletId",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Transactions_CounterWalletId",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Transactions_TransferGroupId",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Transactions_WalletId_TransactionDate",
                table: "Transactions");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Transactions_Amount_Positive",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Categories_CustomerId",
                table: "Categories");

            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_CategoryId_WalletId_Year_Month",
                table: "Budgets");

            migrationBuilder.DropIndex(
                name: "IX_Budgets_CustomerId_Year_Month",
                table: "Budgets");

            migrationBuilder.DropIndex(
                name: "IX_Budgets_WalletId",
                table: "Budgets");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Budgets_Amount_Positive",
                table: "Budgets");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Budgets_Month_Range",
                table: "Budgets");

            migrationBuilder.DropColumn(
                name: "CounterWalletId",
                table: "Transactions");

            migrationBuilder.DropColumn(
                name: "TransferGroupId",
                table: "Transactions");

            migrationBuilder.DropColumn(
                name: "CustomerId",
                table: "Categories");

            migrationBuilder.DropColumn(
                name: "CustomerId",
                table: "Budgets");

            migrationBuilder.RenameColumn(
                name: "InitialBalance",
                table: "Wallets",
                newName: "Balance");

            migrationBuilder.AddColumn<DateTime>(
                name: "EndDate",
                table: "Wallets",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<decimal>(
                name: "GoalAmount",
                table: "Wallets",
                type: "numeric(18,2)",
                nullable: true);

            migrationBuilder.AlterColumn<Guid>(
                name: "CategoryId",
                table: "Transactions",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"),
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldNullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Color",
                table: "Transactions",
                type: "character varying(7)",
                maxLength: 7,
                nullable: true);

            migrationBuilder.AddColumn<bool>(
                name: "IsRecurring",
                table: "Transactions",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AlterColumn<Guid>(
                name: "WalletId",
                table: "Budgets",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"),
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldNullable: true);

            migrationBuilder.AddColumn<decimal>(
                name: "SpentAmount",
                table: "Budgets",
                type: "numeric(18,2)",
                nullable: false,
                defaultValue: 0m);

            migrationBuilder.CreateIndex(
                name: "IX_Transactions_TransactionDate",
                table: "Transactions",
                column: "TransactionDate");

            migrationBuilder.CreateIndex(
                name: "IX_Transactions_WalletId",
                table: "Transactions",
                column: "WalletId");

            migrationBuilder.CreateIndex(
                name: "IX_Budgets_WalletId_Month_Year",
                table: "Budgets",
                columns: new[] { "WalletId", "Month", "Year" });
        }
    }
}

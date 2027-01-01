using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20270101025857_AssistantAndBankLinks : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<DateTime>(
            name: "AiConsentAt",
            table: "Customers",
            type: "timestamp with time zone",
            nullable: true);

        migrationBuilder.CreateTable(
            name: "AiUsages",
            columns: table => new
            {
                CustomerId = table.Column<Guid>(type: "uuid", nullable: false),
                Day = table.Column<DateOnly>(type: "date", nullable: false),
                Feature = table.Column<int>(type: "integer", nullable: false),
                Count = table.Column<int>(type: "integer", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_AiUsages", x => new { x.CustomerId, x.Day, x.Feature });
                table.ForeignKey(
                    name: "FK_AiUsages_Customers_CustomerId",
                    column: x => x.CustomerId,
                    principalTable: "Customers",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "BankLinks",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                WalletId = table.Column<Guid>(type: "uuid", nullable: false),
                KeyHash = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                LastReceivedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_BankLinks", x => x.Id);
                table.ForeignKey(
                    name: "FK_BankLinks_Wallets_WalletId",
                    column: x => x.WalletId,
                    principalTable: "Wallets",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "BankTransactions",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                BankLinkId = table.Column<Guid>(type: "uuid", nullable: false),
                ExternalId = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                BankName = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                IsIncome = table.Column<bool>(type: "boolean", nullable: false),
                Amount = table.Column<decimal>(type: "numeric(18,2)", precision: 18, scale: 2, nullable: false),
                OccurredAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                Content = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: false),
                HandledAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_BankTransactions", x => x.Id);
                table.ForeignKey(
                    name: "FK_BankTransactions_BankLinks_BankLinkId",
                    column: x => x.BankLinkId,
                    principalTable: "BankLinks",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateIndex(
            name: "IX_BankLinks_KeyHash",
            table: "BankLinks",
            column: "KeyHash",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_BankLinks_WalletId",
            table: "BankLinks",
            column: "WalletId",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_BankTransactions_BankLinkId_ExternalId",
            table: "BankTransactions",
            columns: new[] { "BankLinkId", "ExternalId" },
            unique: true);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(
            name: "AiUsages");

        migrationBuilder.DropTable(
            name: "BankTransactions");

        migrationBuilder.DropTable(
            name: "BankLinks");

        migrationBuilder.DropColumn(
            name: "AiConsentAt",
            table: "Customers");
    }
}

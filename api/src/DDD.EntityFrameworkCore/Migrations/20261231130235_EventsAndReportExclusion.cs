using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20261231130235_EventsAndReportExclusion : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<Guid>(
            name: "EventId",
            table: "Transactions",
            type: "uuid",
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "ExcludeFromReport",
            table: "Transactions",
            type: "boolean",
            nullable: false,
            defaultValue: false);

        migrationBuilder.CreateTable(
            name: "Events",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                CustomerId = table.Column<Guid>(type: "uuid", nullable: false),
                Name = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                StartDate = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                EndDate = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                WalletId = table.Column<Guid>(type: "uuid", nullable: true),
                CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_Events", x => x.Id);
                table.ForeignKey(
                    name: "FK_Events_Customers_CustomerId",
                    column: x => x.CustomerId,
                    principalTable: "Customers",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_Events_Wallets_WalletId",
                    column: x => x.WalletId,
                    principalTable: "Wallets",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.SetNull);
            });

        migrationBuilder.CreateIndex(
            name: "IX_Transactions_EventId",
            table: "Transactions",
            column: "EventId");

        migrationBuilder.CreateIndex(
            name: "IX_Events_CustomerId",
            table: "Events",
            column: "CustomerId");

        migrationBuilder.CreateIndex(
            name: "IX_Events_WalletId",
            table: "Events",
            column: "WalletId");

        migrationBuilder.AddForeignKey(
            name: "FK_Transactions_Events_EventId",
            table: "Transactions",
            column: "EventId",
            principalTable: "Events",
            principalColumn: "Id",
            onDelete: ReferentialAction.SetNull);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropForeignKey(
            name: "FK_Transactions_Events_EventId",
            table: "Transactions");

        migrationBuilder.DropTable(
            name: "Events");

        migrationBuilder.DropIndex(
            name: "IX_Transactions_EventId",
            table: "Transactions");

        migrationBuilder.DropColumn(
            name: "EventId",
            table: "Transactions");

        migrationBuilder.DropColumn(
            name: "ExcludeFromReport",
            table: "Transactions");
    }
}

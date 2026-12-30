using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class AddWalletSharing : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<Guid>(
            name: "CreatedByCustomerId",
            table: "Transactions",
            type: "uuid",
            nullable: true);

        migrationBuilder.AddColumn<Guid>(
            name: "MovedFromWalletId",
            table: "Transactions",
            type: "uuid",
            nullable: true);

        migrationBuilder.CreateTable(
            name: "WalletShares",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                WalletId = table.Column<Guid>(type: "uuid", nullable: false),
                InvitedEmail = table.Column<string>(type: "character varying(255)", maxLength: 255, nullable: false),
                CustomerId = table.Column<Guid>(type: "uuid", nullable: true),
                Permission = table.Column<int>(type: "integer", nullable: false),
                CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                AcceptedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_WalletShares", x => x.Id);
                table.ForeignKey(
                    name: "FK_WalletShares_Customers_CustomerId",
                    column: x => x.CustomerId,
                    principalTable: "Customers",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_WalletShares_Wallets_WalletId",
                    column: x => x.WalletId,
                    principalTable: "Wallets",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateIndex(
            name: "IX_WalletShares_CustomerId_WalletId",
            table: "WalletShares",
            columns: new[] { "CustomerId", "WalletId" });

        migrationBuilder.CreateIndex(
            name: "IX_WalletShares_InvitedEmail",
            table: "WalletShares",
            column: "InvitedEmail");

        migrationBuilder.CreateIndex(
            name: "IX_WalletShares_WalletId_InvitedEmail",
            table: "WalletShares",
            columns: new[] { "WalletId", "InvitedEmail" },
            unique: true);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(
            name: "WalletShares");

        migrationBuilder.DropColumn(
            name: "CreatedByCustomerId",
            table: "Transactions");

        migrationBuilder.DropColumn(
            name: "MovedFromWalletId",
            table: "Transactions");
    }
}

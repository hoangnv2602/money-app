using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20270102060754_GooglePlayPurchases : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<string>(
            name: "GooglePlayProductId",
            table: "SubscriptionPlans",
            type: "character varying(100)",
            maxLength: 100,
            nullable: true);

        migrationBuilder.CreateTable(
            name: "StorePurchases",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                CustomerId = table.Column<Guid>(type: "uuid", nullable: false),
                SubscriptionId = table.Column<Guid>(type: "uuid", nullable: true),
                Store = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                ProductId = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                PurchaseToken = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: false),
                State = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                ExpiresAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                NextCheckAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_StorePurchases", x => x.Id);
                table.ForeignKey(
                    name: "FK_StorePurchases_Customers_CustomerId",
                    column: x => x.CustomerId,
                    principalTable: "Customers",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_StorePurchases_Subscriptions_SubscriptionId",
                    column: x => x.SubscriptionId,
                    principalTable: "Subscriptions",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.SetNull);
            });

        migrationBuilder.CreateIndex(
            name: "IX_SubscriptionPlans_GooglePlayProductId",
            table: "SubscriptionPlans",
            column: "GooglePlayProductId",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_StorePurchases_CustomerId",
            table: "StorePurchases",
            column: "CustomerId");

        migrationBuilder.CreateIndex(
            name: "IX_StorePurchases_NextCheckAt",
            table: "StorePurchases",
            column: "NextCheckAt");

        migrationBuilder.CreateIndex(
            name: "IX_StorePurchases_PurchaseToken",
            table: "StorePurchases",
            column: "PurchaseToken",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_StorePurchases_SubscriptionId",
            table: "StorePurchases",
            column: "SubscriptionId");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(
            name: "StorePurchases");

        migrationBuilder.DropIndex(
            name: "IX_SubscriptionPlans_GooglePlayProductId",
            table: "SubscriptionPlans");

        migrationBuilder.DropColumn(
            name: "GooglePlayProductId",
            table: "SubscriptionPlans");
    }
}

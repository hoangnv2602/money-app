using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20261231101932_BankTransferPayments : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropCheckConstraint(
            name: "CK_Subscriptions_PaymentMethod",
            table: "Subscriptions");

        migrationBuilder.CreateTable(
            name: "BankAccounts",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                BankName = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                AccountNumber = table.Column<string>(type: "character varying(30)", maxLength: 30, nullable: false),
                AccountName = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                IsEnabled = table.Column<bool>(type: "boolean", nullable: false),
                UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                UpdatedBy = table.Column<Guid>(type: "uuid", nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_BankAccounts", x => x.Id);
            });

        migrationBuilder.CreateTable(
            name: "TransferOrders",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                CustomerId = table.Column<Guid>(type: "uuid", nullable: false),
                SubscriptionPlanId = table.Column<Guid>(type: "uuid", nullable: false),
                Code = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                Amount = table.Column<decimal>(type: "numeric(18,2)", nullable: false),
                Status = table.Column<int>(type: "integer", nullable: false),
                CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                ReportedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                ProcessedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                ProcessedBy = table.Column<Guid>(type: "uuid", nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_TransferOrders", x => x.Id);
                table.ForeignKey(
                    name: "FK_TransferOrders_Customers_CustomerId",
                    column: x => x.CustomerId,
                    principalTable: "Customers",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_TransferOrders_SubscriptionPlans_SubscriptionPlanId",
                    column: x => x.SubscriptionPlanId,
                    principalTable: "SubscriptionPlans",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
            });

        // Chưa từng có cổng thanh toán thật: mọi gói cũ đều do cấp tay hoặc dữ liệu mẫu, "Stripe" chỉ là
        // giá trị mặc định. Phải đổi trước, không thì ràng buộc mới từ chối các dòng này.
        migrationBuilder.Sql("""UPDATE "Subscriptions" SET "PaymentMethod" = 'Manual';""");

        migrationBuilder.AddCheckConstraint(
            name: "CK_Subscriptions_PaymentMethod",
            table: "Subscriptions",
            sql: "\"PaymentMethod\" IN ('BankTransfer', 'AppStore', 'GooglePlay', 'Manual')");

        migrationBuilder.CreateIndex(
            name: "IX_TransferOrders_Code",
            table: "TransferOrders",
            column: "Code",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "IX_TransferOrders_CustomerId_CreatedAt",
            table: "TransferOrders",
            columns: new[] { "CustomerId", "CreatedAt" });

        migrationBuilder.CreateIndex(
            name: "IX_TransferOrders_Status_CreatedAt",
            table: "TransferOrders",
            columns: new[] { "Status", "CreatedAt" });

        migrationBuilder.CreateIndex(
            name: "IX_TransferOrders_SubscriptionPlanId",
            table: "TransferOrders",
            column: "SubscriptionPlanId");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(
            name: "BankAccounts");

        migrationBuilder.DropTable(
            name: "TransferOrders");

        migrationBuilder.DropCheckConstraint(
            name: "CK_Subscriptions_PaymentMethod",
            table: "Subscriptions");

        migrationBuilder.Sql("""UPDATE "Subscriptions" SET "PaymentMethod" = 'Stripe';""");

        migrationBuilder.AddCheckConstraint(
            name: "CK_Subscriptions_PaymentMethod",
            table: "Subscriptions",
            sql: "\"PaymentMethod\" IN ('Stripe', 'IAP')");
    }
}

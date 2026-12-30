using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class AddCustomerDevicesAndPlanDeviceLimit : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // defaultValue: 1 chứ không phải 0 mà EF sinh ra. Gói đã tồn tại sẽ nhận giá
            // trị này, và 0 nghĩa là người đang trả tiền không đăng nhập được ở đâu cả.
            // 1 là mức tối thiểu an toàn — số thật của từng gói do web admin đặt lại.
            migrationBuilder.AddColumn<int>(
                name: "MaxDevices",
                table: "SubscriptionPlans",
                type: "integer",
                nullable: false,
                defaultValue: 1);

            migrationBuilder.AddColumn<Guid>(
                name: "CustomerDeviceId",
                table: "RefreshTokens",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "CustomerDevices",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CustomerId = table.Column<Guid>(type: "uuid", nullable: false),
                    DeviceId = table.Column<string>(type: "character varying(128)", maxLength: 128, nullable: false),
                    DeviceName = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Platform = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    FcmToken = table.Column<string>(type: "character varying(4096)", maxLength: 4096, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    LastSeenAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    RevokedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CustomerDevices", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CustomerDevices_Customers_CustomerId",
                        column: x => x.CustomerId,
                        principalTable: "Customers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_RefreshTokens_CustomerDeviceId",
                table: "RefreshTokens",
                column: "CustomerDeviceId");

            migrationBuilder.CreateIndex(
                name: "IX_CustomerDevices_CustomerId_DeviceId",
                table: "CustomerDevices",
                columns: new[] { "CustomerId", "DeviceId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CustomerDevices_CustomerId_RevokedAt",
                table: "CustomerDevices",
                columns: new[] { "CustomerId", "RevokedAt" });

            migrationBuilder.AddForeignKey(
                name: "FK_RefreshTokens_CustomerDevices_CustomerDeviceId",
                table: "RefreshTokens",
                column: "CustomerDeviceId",
                principalTable: "CustomerDevices",
                principalColumn: "Id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_RefreshTokens_CustomerDevices_CustomerDeviceId",
                table: "RefreshTokens");

            migrationBuilder.DropTable(
                name: "CustomerDevices");

            migrationBuilder.DropIndex(
                name: "IX_RefreshTokens_CustomerDeviceId",
                table: "RefreshTokens");

            migrationBuilder.DropColumn(
                name: "MaxDevices",
                table: "SubscriptionPlans");

            migrationBuilder.DropColumn(
                name: "CustomerDeviceId",
                table: "RefreshTokens");
        }
    }
}

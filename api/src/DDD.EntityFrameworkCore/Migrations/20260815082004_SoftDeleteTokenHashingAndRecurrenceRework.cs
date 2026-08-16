using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class SoftDeleteTokenHashingAndRecurrenceRework : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Goals_Customers_CustomerId",
                table: "Goals");

            migrationBuilder.DropForeignKey(
                name: "FK_Goals_Wallets_WalletId",
                table: "Goals");

            migrationBuilder.DropForeignKey(
                name: "FK_RecurringRules_Customers_CustomerId",
                table: "RecurringRules");

            migrationBuilder.DropForeignKey(
                name: "FK_RecurringRules_Wallets_WalletId",
                table: "RecurringRules");

            migrationBuilder.DropForeignKey(
                name: "FK_RefreshTokens_Customers_CustomerId",
                table: "RefreshTokens");

            migrationBuilder.DropForeignKey(
                name: "FK_Reminders_Customers_CustomerId",
                table: "Reminders");

            migrationBuilder.DropForeignKey(
                name: "FK_Subscriptions_Customers_CustomerId",
                table: "Subscriptions");

            migrationBuilder.DropIndex(
                name: "IX_Transactions_RecurringRuleId",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Subscriptions_CustomerId",
                table: "Subscriptions");

            migrationBuilder.DropIndex(
                name: "IX_RefreshTokens_Token",
                table: "RefreshTokens");

            migrationBuilder.DropIndex(
                name: "IX_PasswordResetTokens_Email",
                table: "PasswordResetTokens");

            migrationBuilder.DropColumn(
                name: "Token",
                table: "RefreshTokens");

            migrationBuilder.RenameColumn(
                name: "FrequencyDays",
                table: "RecurringRules",
                newName: "Frequency");

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "Wallets",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "DeletedAt",
                table: "Transactions",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "TokenHash",
                table: "RefreshTokens",
                type: "character varying(128)",
                maxLength: 128,
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "LastRunDate",
                table: "RecurringRules",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "UserType",
                table: "PasswordResetTokens",
                type: "integer",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.CreateIndex(
                name: "IX_Transactions_RecurringRuleId_TransactionDate",
                table: "Transactions",
                columns: new[] { "RecurringRuleId", "TransactionDate" },
                unique: true,
                filter: "\"RecurringRuleId\" IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_Subscriptions_CustomerId_Status",
                table: "Subscriptions",
                columns: new[] { "CustomerId", "Status" });

            migrationBuilder.AddCheckConstraint(
                name: "CK_Subscriptions_PaymentMethod",
                table: "Subscriptions",
                sql: "\"PaymentMethod\" IN ('Stripe', 'IAP')");

            migrationBuilder.AddCheckConstraint(
                name: "CK_Subscriptions_Status",
                table: "Subscriptions",
                sql: "\"Status\" IN ('Active', 'Expired', 'Cancelled')");

            migrationBuilder.CreateIndex(
                name: "IX_Reminders_IsSent_RemindAt",
                table: "Reminders",
                columns: new[] { "IsSent", "RemindAt" });

            migrationBuilder.CreateIndex(
                name: "IX_RefreshTokens_TokenHash",
                table: "RefreshTokens",
                column: "TokenHash",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_RecurringRules_IsActive_NextRunDate",
                table: "RecurringRules",
                columns: new[] { "IsActive", "NextRunDate" });

            migrationBuilder.AddCheckConstraint(
                name: "CK_RecurringRules_Amount_Positive",
                table: "RecurringRules",
                sql: "\"Amount\" > 0");

            migrationBuilder.AddCheckConstraint(
                name: "CK_RecurringRules_DayOfMonth_Range",
                table: "RecurringRules",
                sql: "\"DayOfMonth\" IS NULL OR \"DayOfMonth\" BETWEEN 1 AND 31");

            migrationBuilder.CreateIndex(
                name: "IX_PasswordResetTokens_Email_UserType",
                table: "PasswordResetTokens",
                columns: new[] { "Email", "UserType" });

            migrationBuilder.AddForeignKey(
                name: "FK_Goals_Customers_CustomerId",
                table: "Goals",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Goals_Wallets_WalletId",
                table: "Goals",
                column: "WalletId",
                principalTable: "Wallets",
                principalColumn: "Id",
                onDelete: ReferentialAction.SetNull);

            migrationBuilder.AddForeignKey(
                name: "FK_RecurringRules_Customers_CustomerId",
                table: "RecurringRules",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_RecurringRules_Wallets_WalletId",
                table: "RecurringRules",
                column: "WalletId",
                principalTable: "Wallets",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_RefreshTokens_Customers_CustomerId",
                table: "RefreshTokens",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Reminders_Customers_CustomerId",
                table: "Reminders",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Subscriptions_Customers_CustomerId",
                table: "Subscriptions",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            // --- Chuyển dữ liệu cũ sang ngữ nghĩa mới ---

            // Quyền đổi tên theo module: "Books" là tên từ thời còn entity Book.
            // UPDATE tại chỗ để giữ nguyên Id, nhờ vậy các role đã gán không mất quyền
            // (seeder sẽ coi "books.*" là quyền lạ và xoá kèm liên kết).
            migrationBuilder.Sql("""
                UPDATE "Permissions"
                SET "Name" = REPLACE("Name", 'books.', 'transactions.'),
                    "Module" = 'Transactions',
                    "DisplayName" = REPLACE("DisplayName", 'sổ', 'giao dịch')
                WHERE "Name" LIKE 'books.%';
                """);

            // Vé đặt lại mật khẩu cũ không có UserType; toàn bộ luồng cũ do app mobile dùng.
            migrationBuilder.Sql("""
                UPDATE "PasswordResetTokens" SET "UserType" = 1 WHERE "UserType" = 0;
                """);

            // FrequencyDays (số ngày) -> Frequency (enum chu kỳ).
            migrationBuilder.Sql("""
                UPDATE "RecurringRules"
                SET "Frequency" = CASE "Frequency"
                    WHEN 1   THEN 1   -- Daily
                    WHEN 7   THEN 2   -- Weekly
                    WHEN 14  THEN 3   -- BiWeekly
                    WHEN 90  THEN 5   -- Quarterly
                    WHEN 365 THEN 6   -- Yearly
                    ELSE 4            -- Monthly: mặc định cũ là 30 ngày
                END;
                """);

            // Chu kỳ theo tháng phải có mốc ngày; suy từ ngày chạy kế tiếp đang lưu.
            migrationBuilder.Sql("""
                UPDATE "RecurringRules"
                SET "DayOfMonth" = EXTRACT(DAY FROM "NextRunDate")
                WHERE "DayOfMonth" IS NULL AND "Frequency" IN (4, 5, 6);
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Goals_Customers_CustomerId",
                table: "Goals");

            migrationBuilder.DropForeignKey(
                name: "FK_Goals_Wallets_WalletId",
                table: "Goals");

            migrationBuilder.DropForeignKey(
                name: "FK_RecurringRules_Customers_CustomerId",
                table: "RecurringRules");

            migrationBuilder.DropForeignKey(
                name: "FK_RecurringRules_Wallets_WalletId",
                table: "RecurringRules");

            migrationBuilder.DropForeignKey(
                name: "FK_RefreshTokens_Customers_CustomerId",
                table: "RefreshTokens");

            migrationBuilder.DropForeignKey(
                name: "FK_Reminders_Customers_CustomerId",
                table: "Reminders");

            migrationBuilder.DropForeignKey(
                name: "FK_Subscriptions_Customers_CustomerId",
                table: "Subscriptions");

            migrationBuilder.DropIndex(
                name: "IX_Transactions_RecurringRuleId_TransactionDate",
                table: "Transactions");

            migrationBuilder.DropIndex(
                name: "IX_Subscriptions_CustomerId_Status",
                table: "Subscriptions");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Subscriptions_PaymentMethod",
                table: "Subscriptions");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Subscriptions_Status",
                table: "Subscriptions");

            migrationBuilder.DropIndex(
                name: "IX_Reminders_IsSent_RemindAt",
                table: "Reminders");

            migrationBuilder.DropIndex(
                name: "IX_RefreshTokens_TokenHash",
                table: "RefreshTokens");

            migrationBuilder.DropIndex(
                name: "IX_RecurringRules_IsActive_NextRunDate",
                table: "RecurringRules");

            migrationBuilder.DropCheckConstraint(
                name: "CK_RecurringRules_Amount_Positive",
                table: "RecurringRules");

            migrationBuilder.DropCheckConstraint(
                name: "CK_RecurringRules_DayOfMonth_Range",
                table: "RecurringRules");

            migrationBuilder.DropIndex(
                name: "IX_PasswordResetTokens_Email_UserType",
                table: "PasswordResetTokens");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "Wallets");

            migrationBuilder.DropColumn(
                name: "DeletedAt",
                table: "Transactions");

            migrationBuilder.DropColumn(
                name: "TokenHash",
                table: "RefreshTokens");

            migrationBuilder.DropColumn(
                name: "LastRunDate",
                table: "RecurringRules");

            migrationBuilder.DropColumn(
                name: "UserType",
                table: "PasswordResetTokens");

            migrationBuilder.RenameColumn(
                name: "Frequency",
                table: "RecurringRules",
                newName: "FrequencyDays");

            migrationBuilder.AddColumn<string>(
                name: "Token",
                table: "RefreshTokens",
                type: "character varying(500)",
                maxLength: 500,
                nullable: false,
                defaultValue: "");

            migrationBuilder.CreateIndex(
                name: "IX_Transactions_RecurringRuleId",
                table: "Transactions",
                column: "RecurringRuleId");

            migrationBuilder.CreateIndex(
                name: "IX_Subscriptions_CustomerId",
                table: "Subscriptions",
                column: "CustomerId");

            migrationBuilder.CreateIndex(
                name: "IX_RefreshTokens_Token",
                table: "RefreshTokens",
                column: "Token",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_PasswordResetTokens_Email",
                table: "PasswordResetTokens",
                column: "Email");

            migrationBuilder.AddForeignKey(
                name: "FK_Goals_Customers_CustomerId",
                table: "Goals",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_Goals_Wallets_WalletId",
                table: "Goals",
                column: "WalletId",
                principalTable: "Wallets",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_RecurringRules_Customers_CustomerId",
                table: "RecurringRules",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_RecurringRules_Wallets_WalletId",
                table: "RecurringRules",
                column: "WalletId",
                principalTable: "Wallets",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_RefreshTokens_Customers_CustomerId",
                table: "RefreshTokens",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_Reminders_Customers_CustomerId",
                table: "Reminders",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_Subscriptions_Customers_CustomerId",
                table: "Subscriptions",
                column: "CustomerId",
                principalTable: "Customers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }
    }
}

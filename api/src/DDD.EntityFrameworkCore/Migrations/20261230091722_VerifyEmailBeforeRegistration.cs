using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class VerifyEmailBeforeRegistration : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        // Mã cũ gắn với tài khoản, mã mới gắn với email: để lại dòng nào là khoá chính trùng
        // hoặc rỗng. Mã chỉ sống 15 phút nên xoá không mất gì.
        migrationBuilder.Sql("DELETE FROM \"EmailVerificationCodes\";");

        migrationBuilder.DropForeignKey(
            name: "FK_EmailVerificationCodes_Customers_CustomerId",
            table: "EmailVerificationCodes");

        migrationBuilder.DropPrimaryKey(
            name: "PK_EmailVerificationCodes",
            table: "EmailVerificationCodes");

        migrationBuilder.DropColumn(
            name: "CustomerId",
            table: "EmailVerificationCodes");

        migrationBuilder.AddColumn<string>(
            name: "Email",
            table: "EmailVerificationCodes",
            type: "character varying(255)",
            maxLength: 255,
            nullable: false,
            defaultValue: "");

        migrationBuilder.AddPrimaryKey(
            name: "PK_EmailVerificationCodes",
            table: "EmailVerificationCodes",
            column: "Email");
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.Sql("DELETE FROM \"EmailVerificationCodes\";");

        migrationBuilder.DropPrimaryKey(
            name: "PK_EmailVerificationCodes",
            table: "EmailVerificationCodes");

        migrationBuilder.DropColumn(
            name: "Email",
            table: "EmailVerificationCodes");

        migrationBuilder.AddColumn<Guid>(
            name: "CustomerId",
            table: "EmailVerificationCodes",
            type: "uuid",
            nullable: false,
            defaultValue: new Guid("00000000-0000-0000-0000-000000000000"));

        migrationBuilder.AddPrimaryKey(
            name: "PK_EmailVerificationCodes",
            table: "EmailVerificationCodes",
            column: "CustomerId");

        migrationBuilder.AddForeignKey(
            name: "FK_EmailVerificationCodes_Customers_CustomerId",
            table: "EmailVerificationCodes",
            column: "CustomerId",
            principalTable: "Customers",
            principalColumn: "Id",
            onDelete: ReferentialAction.Cascade);
    }
}

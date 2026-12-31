using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20261231133648_CreditWalletsOrderAndCategoryVisibility : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<DateOnly>(
            name: "CreditDueNotifiedFor",
            table: "Wallets",
            type: "date",
            nullable: true);

        migrationBuilder.AddColumn<decimal>(
            name: "CreditLimit",
            table: "Wallets",
            type: "numeric(18,2)",
            nullable: true);

        migrationBuilder.AddColumn<List<Guid>>(
            name: "HiddenCategoryIds",
            table: "Wallets",
            type: "uuid[]",
            nullable: false,
            defaultValueSql: "'{}'::uuid[]");

        migrationBuilder.AddColumn<int>(
            name: "PaymentDueDay",
            table: "Wallets",
            type: "integer",
            nullable: true);

        migrationBuilder.AddColumn<int>(
            name: "SortOrder",
            table: "Wallets",
            type: "integer",
            nullable: true);

        migrationBuilder.AddColumn<int>(
            name: "StatementDay",
            table: "Wallets",
            type: "integer",
            nullable: true);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(
            name: "CreditDueNotifiedFor",
            table: "Wallets");

        migrationBuilder.DropColumn(
            name: "CreditLimit",
            table: "Wallets");

        migrationBuilder.DropColumn(
            name: "HiddenCategoryIds",
            table: "Wallets");

        migrationBuilder.DropColumn(
            name: "PaymentDueDay",
            table: "Wallets");

        migrationBuilder.DropColumn(
            name: "SortOrder",
            table: "Wallets");

        migrationBuilder.DropColumn(
            name: "StatementDay",
            table: "Wallets");
    }
}

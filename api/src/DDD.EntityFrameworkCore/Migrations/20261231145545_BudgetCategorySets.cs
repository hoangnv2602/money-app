using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20261231145545_BudgetCategorySets : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropIndex(
            name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_StartDate",
            table: "Budgets");

        migrationBuilder.AddColumn<List<Guid>>(
            name: "ExtraCategoryIds",
            table: "Budgets",
            type: "uuid[]",
            nullable: false,
            defaultValueSql: "'{}'::uuid[]");

        migrationBuilder.AddColumn<bool>(
            name: "IsRemaining",
            table: "Budgets",
            type: "boolean",
            nullable: false,
            defaultValue: false);

        migrationBuilder.CreateIndex(
            name: "IX_Budgets_CustomerId_CategoryId_IsRemaining_WalletId_Currency~",
            table: "Budgets",
            columns: new[] { "CustomerId", "CategoryId", "IsRemaining", "WalletId", "Currency", "StartDate" },
            unique: true,
            filter: "\"DeletedAt\" IS NULL")
            .Annotation("Npgsql:NullsDistinct", false);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropIndex(
            name: "IX_Budgets_CustomerId_CategoryId_IsRemaining_WalletId_Currency~",
            table: "Budgets");

        migrationBuilder.DropColumn(
            name: "ExtraCategoryIds",
            table: "Budgets");

        migrationBuilder.DropColumn(
            name: "IsRemaining",
            table: "Budgets");

        migrationBuilder.CreateIndex(
            name: "IX_Budgets_CustomerId_CategoryId_WalletId_Currency_StartDate",
            table: "Budgets",
            columns: new[] { "CustomerId", "CategoryId", "WalletId", "Currency", "StartDate" },
            unique: true,
            filter: "\"DeletedAt\" IS NULL")
            .Annotation("Npgsql:NullsDistinct", false);
    }
}

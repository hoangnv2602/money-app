using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations;

/// <inheritdoc />
public partial class _20261231151415_RecurringBills : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<bool>(
            name: "IsBill",
            table: "RecurringRules",
            type: "boolean",
            nullable: false,
            defaultValue: false);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(
            name: "IsBill",
            table: "RecurringRules");
    }
}

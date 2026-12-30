using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DDD.EntityFrameworkCore.Migrations
{
    /// <inheritdoc />
    public partial class AddReminderNotifiedAt : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTime>(
                name: "NotifiedAt",
                table: "Reminders",
                type: "timestamp with time zone",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "NotifiedAt",
                table: "Reminders");
        }
    }
}

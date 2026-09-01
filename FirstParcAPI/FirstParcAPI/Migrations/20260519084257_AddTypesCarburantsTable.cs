using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace FirstParcAPI.Migrations
{
    /// <inheritdoc />
    public partial class AddTypesCarburantsTable : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "TypesCarburants",
                columns: table => new
                {
                    Type = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    PrixLitre = table.Column<decimal>(type: "numeric(10,3)", nullable: true),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TypesCarburants", x => x.Type);
                });

            migrationBuilder.CreateIndex(
                name: "IX_TypesCarburants_Type",
                table: "TypesCarburants",
                column: "Type",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "TypesCarburants");
        }
    }
}

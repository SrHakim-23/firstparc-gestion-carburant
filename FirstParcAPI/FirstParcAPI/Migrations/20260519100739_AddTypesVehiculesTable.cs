using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace FirstParcAPI.Migrations
{
    /// <inheritdoc />
    public partial class AddTypesVehiculesTable : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropPrimaryKey(
                name: "PK_TypesVehicules",
                table: "TypesVehicules");

            migrationBuilder.DropIndex(
                name: "IX_TypesVehicules_Code",
                table: "TypesVehicules");

            migrationBuilder.DropColumn(
                name: "Code",
                table: "TypesVehicules");

            migrationBuilder.AddPrimaryKey(
                name: "PK_TypesVehicules",
                table: "TypesVehicules",
                column: "Designation");

            migrationBuilder.CreateIndex(
                name: "IX_TypesVehicules_Designation",
                table: "TypesVehicules",
                column: "Designation",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropPrimaryKey(
                name: "PK_TypesVehicules",
                table: "TypesVehicules");

            migrationBuilder.DropIndex(
                name: "IX_TypesVehicules_Designation",
                table: "TypesVehicules");

            migrationBuilder.AddColumn<string>(
                name: "Code",
                table: "TypesVehicules",
                type: "character varying(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddPrimaryKey(
                name: "PK_TypesVehicules",
                table: "TypesVehicules",
                column: "Code");

            migrationBuilder.CreateIndex(
                name: "IX_TypesVehicules_Code",
                table: "TypesVehicules",
                column: "Code",
                unique: true);
        }
    }
}

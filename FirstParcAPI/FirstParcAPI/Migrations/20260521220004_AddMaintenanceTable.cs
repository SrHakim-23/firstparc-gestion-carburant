using System;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace FirstParcAPI.Migrations
{
    /// <inheritdoc />
    public partial class AddMaintenanceTable : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AlterColumn<string>(
                name: "ValidePar",
                table: "Consommations",
                type: "character varying(50)",
                maxLength: 50,
                nullable: true,
                oldClrType: typeof(string),
                oldType: "text",
                oldNullable: true);

            migrationBuilder.AlterColumn<double>(
                name: "Quantite",
                table: "Consommations",
                type: "numeric(10,2)",
                nullable: false,
                oldClrType: typeof(double),
                oldType: "double precision");

            migrationBuilder.AlterColumn<double>(
                name: "PrixUnitaire",
                table: "Consommations",
                type: "numeric(10,3)",
                nullable: true,
                oldClrType: typeof(double),
                oldType: "double precision",
                oldNullable: true);

            migrationBuilder.AlterColumn<string>(
                name: "Observations",
                table: "Consommations",
                type: "character varying(1000)",
                maxLength: 1000,
                nullable: true,
                oldClrType: typeof(string),
                oldType: "character varying(500)",
                oldMaxLength: 500,
                oldNullable: true);

            migrationBuilder.AlterColumn<double>(
                name: "MontantTotal",
                table: "Consommations",
                type: "numeric(10,2)",
                nullable: true,
                oldClrType: typeof(double),
                oldType: "double precision",
                oldNullable: true);

            migrationBuilder.CreateTable(
                name: "Maintenances",
                columns: table => new
                {
                    Id = table.Column<int>(type: "integer", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    VehiculeImmatriculation = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    DateExpirationAssurance = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    DateExpirationVignette = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    DateExpirationVisiteTechnique = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    KilometrageDernierVidange = table.Column<int>(type: "integer", nullable: true),
                    IntervalleVidangeKm = table.Column<int>(type: "integer", nullable: true),
                    KilometrageDernierPneu = table.Column<int>(type: "integer", nullable: true),
                    IntervallePneuKm = table.Column<int>(type: "integer", nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Maintenances", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Maintenances_Vehicules_VehiculeImmatriculation",
                        column: x => x.VehiculeImmatriculation,
                        principalTable: "Vehicules",
                        principalColumn: "Immatriculation",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_Maintenances_VehiculeImmatriculation",
                table: "Maintenances",
                column: "VehiculeImmatriculation",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "Maintenances");

            migrationBuilder.AlterColumn<string>(
                name: "ValidePar",
                table: "Consommations",
                type: "text",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "character varying(50)",
                oldMaxLength: 50,
                oldNullable: true);

            migrationBuilder.AlterColumn<double>(
                name: "Quantite",
                table: "Consommations",
                type: "double precision",
                nullable: false,
                oldClrType: typeof(double),
                oldType: "numeric(10,2)");

            migrationBuilder.AlterColumn<double>(
                name: "PrixUnitaire",
                table: "Consommations",
                type: "double precision",
                nullable: true,
                oldClrType: typeof(double),
                oldType: "numeric(10,3)",
                oldNullable: true);

            migrationBuilder.AlterColumn<string>(
                name: "Observations",
                table: "Consommations",
                type: "character varying(500)",
                maxLength: 500,
                nullable: true,
                oldClrType: typeof(string),
                oldType: "character varying(1000)",
                oldMaxLength: 1000,
                oldNullable: true);

            migrationBuilder.AlterColumn<double>(
                name: "MontantTotal",
                table: "Consommations",
                type: "double precision",
                nullable: true,
                oldClrType: typeof(double),
                oldType: "numeric(10,2)",
                oldNullable: true);
        }
    }
}

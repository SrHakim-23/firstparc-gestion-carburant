using System;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace FirstParcAPI.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "CartesCarburant",
                columns: table => new
                {
                    NumeroCarte = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    Intitule = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    TypeCarte = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    SoldeCarte = table.Column<double>(type: "double precision", nullable: false),
                    Operateur = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    Departement = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    Direction = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    CodeCarte = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    DateExpiration = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    IsActive = table.Column<bool>(type: "boolean", nullable: false),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CartesCarburant", x => x.NumeroCarte);
                });

            migrationBuilder.CreateTable(
                name: "Chauffeurs",
                columns: table => new
                {
                    Matricule = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    Prenom = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Nom = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Email = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    PasswordHash = table.Column<string>(type: "character varying(255)", maxLength: 255, nullable: true),
                    NCIN = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    NiveauScolaire = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    DateNaissance = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    DateEmbauche = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    Anciennete = table.Column<int>(type: "integer", nullable: true),
                    Telephone = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    TelUrgence = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    Adresse = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: true),
                    Ville = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    CodePostal = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    NumeroPermis = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    CategoriePermis = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    DateExpirationPermis = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    Statut = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Chauffeurs", x => x.Matricule);
                });

            migrationBuilder.CreateTable(
                name: "TypesVehicules",
                columns: table => new
                {
                    Code = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    Designation = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TypesVehicules", x => x.Code);
                });

            migrationBuilder.CreateTable(
                name: "Vehicules",
                columns: table => new
                {
                    Immatriculation = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    NumeroCarteGrise = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    MarqueVehicule = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    TypeVehicule = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    TypeCarburant = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    DateAchat = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    IndexInitial = table.Column<int>(type: "integer", nullable: false),
                    KilometrageActuel = table.Column<int>(type: "integer", nullable: false),
                    Assurance = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                    Statut = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    Observations = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                    ConsommationMoyenne = table.Column<decimal>(type: "numeric(5,2)", nullable: true),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Vehicules", x => x.Immatriculation);
                });

            migrationBuilder.CreateTable(
                name: "Affectations",
                columns: table => new
                {
                    Id = table.Column<int>(type: "integer", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    ChauffeurMatricule = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    VehiculeImmatriculation = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    CarteNumero = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    DateDebut = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    DateFin = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    KilometrageDepart = table.Column<int>(type: "integer", nullable: false),
                    Statut = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    Observations = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Affectations", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Affectations_CartesCarburant_CarteNumero",
                        column: x => x.CarteNumero,
                        principalTable: "CartesCarburant",
                        principalColumn: "NumeroCarte");
                    table.ForeignKey(
                        name: "FK_Affectations_Chauffeurs_ChauffeurMatricule",
                        column: x => x.ChauffeurMatricule,
                        principalTable: "Chauffeurs",
                        principalColumn: "Matricule",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Affectations_Vehicules_VehiculeImmatriculation",
                        column: x => x.VehiculeImmatriculation,
                        principalTable: "Vehicules",
                        principalColumn: "Immatriculation",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Consommations",
                columns: table => new
                {
                    Id = table.Column<int>(type: "integer", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    ChauffeurMatricule = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    VehiculeImmatriculation = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    DateOperation = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    Kilometrage = table.Column<int>(type: "integer", nullable: false),
                    Quantite = table.Column<double>(type: "double precision", nullable: false),
                    PrixUnitaire = table.Column<double>(type: "double precision", nullable: true),
                    MontantTotal = table.Column<double>(type: "double precision", nullable: true),
                    TypeCarburant = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    Pompe = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    Observations = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: true),
                    Statut = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    IsValidated = table.Column<bool>(type: "boolean", nullable: false),
                    DateValidation = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    ValidePar = table.Column<string>(type: "text", nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Consommations", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Consommations_Chauffeurs_ChauffeurMatricule",
                        column: x => x.ChauffeurMatricule,
                        principalTable: "Chauffeurs",
                        principalColumn: "Matricule",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Consommations_Vehicules_VehiculeImmatriculation",
                        column: x => x.VehiculeImmatriculation,
                        principalTable: "Vehicules",
                        principalColumn: "Immatriculation",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Missions",
                columns: table => new
                {
                    Id = table.Column<int>(type: "integer", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    NumeroMission = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    ChauffeurMatricule = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    VehiculeImmatriculation = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    PointDepart = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    PointDepartLat = table.Column<double>(type: "double precision", nullable: false),
                    PointDepartLng = table.Column<double>(type: "double precision", nullable: false),
                    PointArrivee = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    PointArriveeLat = table.Column<double>(type: "double precision", nullable: false),
                    PointArriveeLng = table.Column<double>(type: "double precision", nullable: false),
                    DistanceKm = table.Column<double>(type: "double precision", nullable: false),
                    DureeMinutes = table.Column<int>(type: "integer", nullable: false),
                    DateMission = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    DateDepartReel = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    DateArriveeReelle = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    KilometrageDepart = table.Column<int>(type: "integer", nullable: false),
                    KilometrageArrivee = table.Column<int>(type: "integer", nullable: true),
                    Statut = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    Observations = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    IsDeleted = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Missions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Missions_Chauffeurs_ChauffeurMatricule",
                        column: x => x.ChauffeurMatricule,
                        principalTable: "Chauffeurs",
                        principalColumn: "Matricule",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Missions_Vehicules_VehiculeImmatriculation",
                        column: x => x.VehiculeImmatriculation,
                        principalTable: "Vehicules",
                        principalColumn: "Immatriculation",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_Affectations_CarteNumero",
                table: "Affectations",
                column: "CarteNumero");

            migrationBuilder.CreateIndex(
                name: "IX_Affectations_ChauffeurMatricule",
                table: "Affectations",
                column: "ChauffeurMatricule");

            migrationBuilder.CreateIndex(
                name: "IX_Affectations_Statut",
                table: "Affectations",
                column: "Statut");

            migrationBuilder.CreateIndex(
                name: "IX_Affectations_VehiculeImmatriculation",
                table: "Affectations",
                column: "VehiculeImmatriculation");

            migrationBuilder.CreateIndex(
                name: "IX_CartesCarburant_NumeroCarte",
                table: "CartesCarburant",
                column: "NumeroCarte",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CartesCarburant_Operateur",
                table: "CartesCarburant",
                column: "Operateur");

            migrationBuilder.CreateIndex(
                name: "IX_CartesCarburant_TypeCarte",
                table: "CartesCarburant",
                column: "TypeCarte");

            migrationBuilder.CreateIndex(
                name: "IX_Chauffeurs_Email",
                table: "Chauffeurs",
                column: "Email",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Chauffeurs_Matricule",
                table: "Chauffeurs",
                column: "Matricule",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Consommations_ChauffeurMatricule",
                table: "Consommations",
                column: "ChauffeurMatricule");

            migrationBuilder.CreateIndex(
                name: "IX_Consommations_VehiculeImmatriculation",
                table: "Consommations",
                column: "VehiculeImmatriculation");

            migrationBuilder.CreateIndex(
                name: "IX_Missions_ChauffeurMatricule",
                table: "Missions",
                column: "ChauffeurMatricule");

            migrationBuilder.CreateIndex(
                name: "IX_Missions_NumeroMission",
                table: "Missions",
                column: "NumeroMission",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Missions_Statut",
                table: "Missions",
                column: "Statut");

            migrationBuilder.CreateIndex(
                name: "IX_Missions_VehiculeImmatriculation",
                table: "Missions",
                column: "VehiculeImmatriculation");

            migrationBuilder.CreateIndex(
                name: "IX_TypesVehicules_Code",
                table: "TypesVehicules",
                column: "Code",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Vehicules_Immatriculation",
                table: "Vehicules",
                column: "Immatriculation",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "Affectations");

            migrationBuilder.DropTable(
                name: "Consommations");

            migrationBuilder.DropTable(
                name: "Missions");

            migrationBuilder.DropTable(
                name: "TypesVehicules");

            migrationBuilder.DropTable(
                name: "CartesCarburant");

            migrationBuilder.DropTable(
                name: "Chauffeurs");

            migrationBuilder.DropTable(
                name: "Vehicules");
        }
    }
}

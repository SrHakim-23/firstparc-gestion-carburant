using System;

namespace FirstParcAPI.DTOs
{
    public class ChauffeurDto
    {
        public int Id { get; set; }
        public string Matricule { get; set; } = string.Empty;
        public string Prenom { get; set; } = string.Empty;
        public string Nom { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string? NCIN { get; set; }
        public string? NiveauScolaire { get; set; }
        public DateTime? DateNaissance { get; set; }
        public DateTime? DateEmbauche { get; set; }
        public int? Anciennete { get; set; }
        public string? Telephone { get; set; }
        public string? TelUrgence { get; set; }
        public string? Adresse { get; set; }
        public string? Ville { get; set; }
        public string? CodePostal { get; set; }
        public string? NumeroPermis { get; set; }
        public string? CategoriePermis { get; set; }
        public DateTime? DateExpirationPermis { get; set; }
        public string Statut { get; set; } = "Actif";
    }

    public class CreateChauffeurDto
    {
        public string Matricule { get; set; } = string.Empty;
        public string Prenom { get; set; } = string.Empty;
        public string Nom { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string MotDePasse { get; set; } = string.Empty;
        public string? NCIN { get; set; }
        public string? NiveauScolaire { get; set; }
        public DateTime? DateNaissance { get; set; }
        public DateTime? DateEmbauche { get; set; }
        public int? Anciennete { get; set; }
        public string? Telephone { get; set; }
        public string? TelUrgence { get; set; }
        public string? Adresse { get; set; }
        public string? Ville { get; set; }
        public string? CodePostal { get; set; }
        public string? NumeroPermis { get; set; }
        public string? CategoriePermis { get; set; }
        public DateTime? DateExpirationPermis { get; set; }
        public string Statut { get; set; } = "Actif";
    }

    public class UpdateChauffeurDto
    {
        public string Prenom { get; set; } = string.Empty;
        public string Nom { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string? NCIN { get; set; }
        public string? NiveauScolaire { get; set; }
        public DateTime? DateNaissance { get; set; }
        public DateTime? DateEmbauche { get; set; }
        public int? Anciennete { get; set; }
        public string? Telephone { get; set; }
        public string? TelUrgence { get; set; }
        public string? Adresse { get; set; }
        public string? Ville { get; set; }
        public string? CodePostal { get; set; }
        public string? NumeroPermis { get; set; }
        public string? CategoriePermis { get; set; }
        public DateTime? DateExpirationPermis { get; set; }
        public string Statut { get; set; } = "Actif";
    }

    public class ChangePasswordDto
    {
        public string NouveauMotDePasse { get; set; } = string.Empty;
    }

    public class LoginChauffeurDto
    {
        public string Email { get; set; } = string.Empty;
        public string MotDePasse { get; set; } = string.Empty;
    }

    public class LoginResponseDto
    {
        public string Token { get; set; } = string.Empty;
        public string Matricule { get; set; } = string.Empty;
        public string Prenom { get; set; } = string.Empty;
        public string Nom { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string Statut { get; set; } = string.Empty;
    }
}
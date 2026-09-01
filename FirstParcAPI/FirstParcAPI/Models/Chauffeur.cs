using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("Chauffeurs")]
    public class Chauffeur
    {
        [Key]
        [MaxLength(50)]
        public string Matricule { get; set; } = string.Empty;

        [Required]
        [MaxLength(100)]
        public string Prenom { get; set; } = string.Empty;

        [Required]
        [MaxLength(100)]
        public string Nom { get; set; } = string.Empty;

        [Required]
        [MaxLength(100)]
        public string Email { get; set; } = string.Empty;

        [MaxLength(255)]
        public string? PasswordHash { get; set; }

        [MaxLength(50)]
        public string? NCIN { get; set; }

        [MaxLength(50)]
        public string? NiveauScolaire { get; set; }

        private DateTime? _dateNaissance;
        public DateTime? DateNaissance 
        { 
            get => _dateNaissance;
            set => _dateNaissance = value.HasValue ? DateTime.SpecifyKind(value.Value, DateTimeKind.Utc) : null;
        }

        private DateTime? _dateEmbauche;
        public DateTime? DateEmbauche 
        { 
            get => _dateEmbauche;
            set => _dateEmbauche = value.HasValue ? DateTime.SpecifyKind(value.Value, DateTimeKind.Utc) : null;
        }

        public int? Anciennete { get; set; }

        [MaxLength(50)]
        public string? Telephone { get; set; }

        [MaxLength(50)]
        public string? TelUrgence { get; set; }

        [MaxLength(500)]
        public string? Adresse { get; set; }

        [MaxLength(100)]
        public string? Ville { get; set; }

        [MaxLength(20)]
        public string? CodePostal { get; set; }

        [MaxLength(50)]
        public string? NumeroPermis { get; set; }

        [MaxLength(20)]
        public string? CategoriePermis { get; set; }

        private DateTime? _dateExpirationPermis;
        public DateTime? DateExpirationPermis 
        { 
            get => _dateExpirationPermis;
            set => _dateExpirationPermis = value.HasValue ? DateTime.SpecifyKind(value.Value, DateTimeKind.Utc) : null;
        }

        [MaxLength(20)]
        public string Statut { get; set; } = "Actif";

        // Dates système
        private DateTime _createdAt;
        public DateTime CreatedAt 
        { 
            get => _createdAt;
            set => _createdAt = DateTime.SpecifyKind(value, DateTimeKind.Utc);
        }

        private DateTime? _updatedAt;
        public DateTime? UpdatedAt 
        { 
            get => _updatedAt;
            set => _updatedAt = value.HasValue ? DateTime.SpecifyKind(value.Value, DateTimeKind.Utc) : null;
        }

        public bool IsDeleted { get; set; } = false;

        public virtual ICollection<Affectation> Affectations { get; set; } = new List<Affectation>();
    }
}
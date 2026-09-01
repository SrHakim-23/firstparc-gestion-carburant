using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("CartesCarburant")]
    public class CarteCarburant
    {
        [Key]
        [MaxLength(50)]
        public string NumeroCarte { get; set; } = string.Empty;  

        [Required]
        [MaxLength(200)]
        public string Intitule { get; set; } = string.Empty;

        [Required]
        [MaxLength(50)]
        public string TypeCarte { get; set; } = string.Empty;

        public double SoldeCarte { get; set; }

        [Required]
        [MaxLength(50)]
        public string Operateur { get; set; } = string.Empty;

        [MaxLength(50)]
        public string? Departement { get; set; }

        [MaxLength(50)]
        public string? Direction { get; set; }

        [MaxLength(50)]
        public string? CodeCarte { get; set; }

        // Retour à DateTime avec conversion UTC
        private DateTime? _dateExpiration;
        public DateTime? DateExpiration 
        { 
            get => _dateExpiration;
            set => _dateExpiration = value.HasValue ? DateTime.SpecifyKind(value.Value, DateTimeKind.Utc) : null;
        }
        
        public bool IsActive { get; set; } = true;
        public bool IsDeleted { get; set; } = false;
        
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

        public CarteCarburant()
        {
            _createdAt = DateTime.UtcNow;
            _updatedAt = DateTime.UtcNow;
        }

        public virtual ICollection<Affectation> Affectations { get; set; } = new List<Affectation>();
    }
}
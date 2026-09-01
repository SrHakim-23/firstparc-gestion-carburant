using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("Vehicules")]
    public class Vehicule
    {
        [Key]
        [MaxLength(20)]
        public string Immatriculation { get; set; } = string.Empty;

        [MaxLength(50)]
        public string? NumeroCarteGrise { get; set; }

        [MaxLength(100)]
        public string? MarqueVehicule { get; set; }

        [MaxLength(100)]
        public string? TypeVehicule { get; set; }

        [MaxLength(50)]
        public string? TypeCarburant { get; set; }

        // 🔧 CORRECTION: Spécifier le type de colonne pour PostgreSQL
        [Column(TypeName = "timestamp with time zone")]
        public DateTime DateAchat { get; set; }

        public int IndexInitial { get; set; }

        public int KilometrageActuel { get; set; }

        [Column(TypeName = "decimal(10,2)")]
        public double? ConsommationMoyenne { get; set; }

        [MaxLength(200)]
        public string? Assurance { get; set; }

        [MaxLength(50)]
        public string? Statut { get; set; }

        [MaxLength(1000)]
        public string? Observations { get; set; }

        public bool IsDeleted { get; set; } = false;
        
        [Column(TypeName = "timestamp with time zone")]
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        
        [Column(TypeName = "timestamp with time zone")]
        public DateTime? UpdatedAt { get; set; }

        public virtual ICollection<Affectation> Affectations { get; set; } = new List<Affectation>();
    }
}
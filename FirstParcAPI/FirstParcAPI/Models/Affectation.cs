using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("Affectations")]
    public class Affectation
    {
        [Key]
        public int Id { get; set; }

        [Required]
        [MaxLength(50)]
        public string ChauffeurMatricule { get; set; } = string.Empty;

        [Required]
        [MaxLength(20)]
        public string VehiculeImmatriculation { get; set; } = string.Empty;

        [MaxLength(50)]
        public string? CarteNumero { get; set; }

        [Required]
        [Column(TypeName = "timestamp with time zone")]
        public DateTime DateDebut { get; set; }

        [Column(TypeName = "timestamp with time zone")]
        public DateTime? DateFin { get; set; }

        [Required]
        public int KilometrageDepart { get; set; }

        [MaxLength(20)]
        public string? Statut { get; set; } = "En cours";

        [MaxLength(1000)]
        public string? Observations { get; set; }

        [Column(TypeName = "timestamp with time zone")]  
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        [Column(TypeName = "timestamp with time zone")]  
        public DateTime? UpdatedAt { get; set; }

        public bool IsDeleted { get; set; } = false;

        // Propriétés de navigation (pour les jointures)
        [ForeignKey("ChauffeurMatricule")]
        public virtual Chauffeur? Chauffeur { get; set; }

        [ForeignKey("VehiculeImmatriculation")]
        public virtual Vehicule? Vehicule { get; set; }

        [ForeignKey("CarteNumero")]
        public virtual CarteCarburant? Carte { get; set; }
    }
}
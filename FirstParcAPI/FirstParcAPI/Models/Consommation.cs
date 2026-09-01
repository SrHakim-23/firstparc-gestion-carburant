using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("Consommations")]
    public class Consommation
    {
        [Key]
        public int Id { get; set; }

        [Required]
        [MaxLength(50)]
        public string ChauffeurMatricule { get; set; } = string.Empty;

        [Required]
        [MaxLength(20)]
        public string VehiculeImmatriculation { get; set; } = string.Empty;

        public DateTime DateOperation { get; set; }
        public int Kilometrage { get; set; }
        
        [Column(TypeName = "decimal(10,2)")]
        public double Quantite { get; set; }
        
        [Column(TypeName = "decimal(10,3)")]
        public double? PrixUnitaire { get; set; }
        
        [Column(TypeName = "decimal(10,2)")]
        public double? MontantTotal { get; set; }

        [MaxLength(50)]
        public string? TypeCarburant { get; set; }

        [MaxLength(50)]
        public string? Pompe { get; set; }

        [MaxLength(1000)]
        public string? Observations { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime? UpdatedAt { get; set; }
        public bool IsDeleted { get; set; } = false;

        [ForeignKey("ChauffeurMatricule")]
        public virtual Chauffeur? Chauffeur { get; set; }

        [ForeignKey("VehiculeImmatriculation")]
        public virtual Vehicule? Vehicule { get; set; }
    }
}
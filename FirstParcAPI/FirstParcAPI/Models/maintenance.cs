using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("Maintenances")]
    public class Maintenance
    {
        [Key]
        public int Id { get; set; }

        [Required]
        [MaxLength(20)]
        public string VehiculeImmatriculation { get; set; } = string.Empty;

        public DateTime? DateExpirationAssurance { get; set; }
        public DateTime? DateExpirationVignette { get; set; }
        public DateTime? DateExpirationVisiteTechnique { get; set; }

        public int? KilometrageDernierVidange { get; set; }
        public int? IntervalleVidangeKm { get; set; }

        public int? KilometrageDernierPneu { get; set; }
        public int? IntervallePneuKm { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime? UpdatedAt { get; set; }
        public bool IsDeleted { get; set; } = false;

        [ForeignKey("VehiculeImmatriculation")]
        public virtual Vehicule? Vehicule { get; set; }
    }
}
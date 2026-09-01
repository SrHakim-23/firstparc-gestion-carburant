using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("Missions")]
    public class Mission
    {
        [Key]
        public int Id { get; set; }

        [Required]
        [MaxLength(50)]
        public string NumeroMission { get; set; } = string.Empty;

        [Required]
        [MaxLength(50)]
        public string ChauffeurMatricule { get; set; } = string.Empty;

        [Required]
        [MaxLength(20)]
        public string VehiculeImmatriculation { get; set; } = string.Empty;

        [Required]
        [MaxLength(200)]
        public string PointDepart { get; set; } = string.Empty;

        public double PointDepartLat { get; set; }
        public double PointDepartLng { get; set; }

        [Required]
        [MaxLength(200)]
        public string PointArrivee { get; set; } = string.Empty;

        public double PointArriveeLat { get; set; }
        public double PointArriveeLng { get; set; }

        public double DistanceKm { get; set; }
        public int DureeMinutes { get; set; }

        public DateTime DateMission { get; set; }
        public DateTime? DateDepartReel { get; set; }
        public DateTime? DateArriveeReelle { get; set; }

        public int KilometrageDepart { get; set; }
        public int? KilometrageArrivee { get; set; }

        [MaxLength(20)]
        public string? Statut { get; set; } = "Planifiée";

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
using System;

namespace FirstParcAPI.DTOs
{
    public class MissionDto
    {
        public int Id { get; set; }
        public string NumeroMission { get; set; } = string.Empty;
        public string ChauffeurMatricule { get; set; } = string.Empty;
        public string? ChauffeurNom { get; set; }
        public string? ChauffeurPrenom { get; set; }
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public string? VehiculeLibelle { get; set; }
        public string PointDepart { get; set; } = string.Empty;
        public double PointDepartLat { get; set; }
        public double PointDepartLng { get; set; }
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
        public string? Statut { get; set; }
        public string? Observations { get; set; }
    }

    public class CreateMissionDto
    {
        public string ChauffeurMatricule { get; set; } = string.Empty;
        public string PointDepart { get; set; } = string.Empty;
        public double PointDepartLat { get; set; }
        public double PointDepartLng { get; set; }
        public string PointArrivee { get; set; } = string.Empty;
        public double PointArriveeLat { get; set; }
        public double PointArriveeLng { get; set; }
        public double DistanceKm { get; set; }
        public int DureeMinutes { get; set; }
        public DateTime DateMission { get; set; }
        public int KilometrageDepart { get; set; }
        public string? Observations { get; set; }
    }

    public class UpdateMissionStatutDto
    {
        public string Statut { get; set; } = string.Empty;
        public DateTime? DateDepartReel { get; set; }
        public DateTime? DateArriveeReelle { get; set; }
        public int? KilometrageArrivee { get; set; }
    }
}
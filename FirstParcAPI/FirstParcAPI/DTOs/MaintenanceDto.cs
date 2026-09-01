using System;

namespace FirstParcAPI.DTOs
{
    public class MaintenanceDto
    {
        public int Id { get; set; }
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public string? VehiculeLibelle { get; set; }
        public DateTime? DateExpirationAssurance { get; set; }
        public DateTime? DateExpirationVignette { get; set; }
        public DateTime? DateExpirationVisiteTechnique { get; set; }
        public int? KilometrageDernierVidange { get; set; }
        public int? IntervalleVidangeKm { get; set; }
        public int? KilometrageDernierPneu { get; set; }
        public int? IntervallePneuKm { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    public class CreateMaintenanceDto
    {
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public DateTime? DateExpirationAssurance { get; set; }
        public DateTime? DateExpirationVignette { get; set; }
        public DateTime? DateExpirationVisiteTechnique { get; set; }
        public int? KilometrageDernierVidange { get; set; }
        public int? IntervalleVidangeKm { get; set; }
        public int? KilometrageDernierPneu { get; set; }
        public int? IntervallePneuKm { get; set; }
    }

    public class UpdateMaintenanceDto : CreateMaintenanceDto { }
}
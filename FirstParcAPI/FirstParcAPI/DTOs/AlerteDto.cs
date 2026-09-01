using System;

namespace FirstParcAPI.DTOs
{
    public class AlerteDto
    {
        public int Id { get; set; }
        public string Type { get; set; } = string.Empty;
        public string Message { get; set; } = string.Empty;
        public string Niveau { get; set; } = string.Empty; // Danger, Warning, Info
        public DateTime DateAlerte { get; set; }
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public string? VehiculeLibelle { get; set; }
    }
}
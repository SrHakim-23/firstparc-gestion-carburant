using System;

namespace FirstParcAPI.DTOs
{
    public class ConsommationDto
    {
        public int Id { get; set; }
        public string ChauffeurMatricule { get; set; } = string.Empty;
        public string? ChauffeurNom { get; set; }
        public string? ChauffeurPrenom { get; set; }
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public string? VehiculeLibelle { get; set; }
        public DateTime DateOperation { get; set; }
        public int Kilometrage { get; set; }
        public double Quantite { get; set; }
        public double? PrixUnitaire { get; set; }
        public double? MontantTotal { get; set; }
        public string? TypeCarburant { get; set; }
        public string? Observations { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    public class CreateConsommationDto
    {
        public string ChauffeurMatricule { get; set; } = string.Empty;
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public DateTime DateOperation { get; set; }
        public int Kilometrage { get; set; }
        public double Quantite { get; set; }
        public double? PrixUnitaire { get; set; }
        public string? TypeCarburant { get; set; }
        public string? Observations { get; set; }
    }

    public class UpdateConsommationDto
    {
        public DateTime DateOperation { get; set; }
        public int Kilometrage { get; set; }
        public double Quantite { get; set; }
        public double? PrixUnitaire { get; set; }
        public string? TypeCarburant { get; set; }
        public string? Pompe { get; set; }
        public string? Observations { get; set; }
    }

    public class ValiderConsommationDto
    {
        public string? Observations { get; set; }
    }
}
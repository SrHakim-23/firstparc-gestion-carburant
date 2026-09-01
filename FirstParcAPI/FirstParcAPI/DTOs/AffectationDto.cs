using System;

namespace FirstParcAPI.DTOs
{
    public class AffectationDto
    {
        public int Id { get; set; }
        public string ChauffeurMatricule { get; set; } = string.Empty;
        public string? ChauffeurNom { get; set; }
        public string? ChauffeurPrenom { get; set; }
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public string? VehiculeLibelle { get; set; }
        public string? CarteNumero { get; set; }
        public string? CarteIntitule { get; set; }
        public DateTime DateDebut { get; set; }
        public DateTime? DateFin { get; set; }
        public int KilometrageDepart { get; set; }
        public string? Observations { get; set; }
        public string? Statut { get; set; }  
    }

    public class CreateAffectationDto
    {
        public string ChauffeurMatricule { get; set; } = string.Empty;
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public string? CarteNumero { get; set; }
        public DateTime DateDebut { get; set; }
        public DateTime? DateFin { get; set; }
        public int KilometrageDepart { get; set; }
        public string? Observations { get; set; }
    }

    public class UpdateAffectationDto
    {
        public DateTime? DateFin { get; set; }
        public string? Observations { get; set; }
    }

    public class TerminerAffectationDto
    {
        public DateTime DateFin { get; set; }
    }
}
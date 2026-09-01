namespace FirstParcAPI.DTOs
{
    public class ConsommationDashboardDto
    {
        public int Annee { get; set; }
        public int Mois { get; set; }
        public double TotalLitres { get; set; }
        public double TotalMontant { get; set; }
        public int NombreOperations { get; set; }
        public double ConsommationMoyenne { get; set; }
        public List<MonthlyConsommationDto> MonthlyConsommation { get; set; } = new();
        public List<VehiculeConsommationDto> TopVehicules { get; set; } = new();
        public List<ChauffeurConsommationDto> TopChauffeurs { get; set; } = new();
        public List<PrixRevientKilometriqueDto>? PrixRevientKilometrique { get; set; } = new();
    }

    public class MonthlyConsommationDto
    {
        public int Mois { get; set; }
        public string NomMois { get; set; } = string.Empty;
        public double Litres { get; set; }
        public double Montant { get; set; }
    }

    public class VehiculeConsommationDto
    {
        public string Immatriculation { get; set; } = string.Empty;
        public string Libelle { get; set; } = string.Empty;
        public double Litres { get; set; }
        public double Montant { get; set; }
    }

    public class ChauffeurConsommationDto
    {
        public string Matricule { get; set; } = string.Empty;
        public string NomComplet { get; set; } = string.Empty;
        public double Litres { get; set; }
        public double Montant { get; set; }
    }

    public class PrixRevientKilometriqueDto
    {
        public string VehiculeImmatriculation { get; set; } = string.Empty;
        public double TotalKilometrage { get; set; }
        public double TotalCarburant { get; set; }
        public double PrixRevient { get; set; }  
    }
}
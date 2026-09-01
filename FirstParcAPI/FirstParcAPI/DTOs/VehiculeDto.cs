namespace FirstParcAPI.DTOs
{
    public class VehiculeDto
    {
        public string Immatriculation { get; set; } = string.Empty;
        public string? NumeroCarteGrise { get; set; }
        public string? MarqueVehicule { get; set; }
        public string? TypeVehicule { get; set; }
        public string? TypeCarburant { get; set; }
        public DateTime DateAchat { get; set; }
        public int IndexInitial { get; set; }
        public int KilometrageActuel { get; set; }
        public double? ConsommationMoyenne { get; set; }
        public string? Assurance { get; set; }
        public string? Statut { get; set; }
        public string? Observations { get; set; }
    }

    public class CreateVehiculeDto
    {
        public string Immatriculation { get; set; } = string.Empty;
        public string? NumeroCarteGrise { get; set; }
        public string? MarqueVehicule { get; set; }
        public string? TypeVehicule { get; set; }
        public string? TypeCarburant { get; set; }
        public DateTime DateAchat { get; set; }
        public int IndexInitial { get; set; }
        public int KilometrageActuel { get; set; }
        public double? ConsommationMoyenne { get; set; }
        public string? Assurance { get; set; }
        public string? Statut { get; set; }
        public string? Observations { get; set; }
    }

    public class UpdateVehiculeDto : CreateVehiculeDto { }
}
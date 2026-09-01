using System;

namespace FirstParcAPI.DTOs
{
    public class CarteCarburantDto
    {
        public int Id { get; set; }
        public string NumeroCarte { get; set; } = string.Empty;
        public string Intitule { get; set; } = string.Empty;
        public string TypeCarte { get; set; } = string.Empty;
        public double SoldeCarte { get; set; }
        public string Operateur { get; set; } = string.Empty;
        public string? Departement { get; set; }
        public string? Direction { get; set; }
        public string? CodeCarte { get; set; }
        public DateTime? DateExpiration { get; set; }
        public bool IsActive { get; set; }
    }

    public class CreateCarteCarburantDto
    {
        public string NumeroCarte { get; set; } = string.Empty;
        public string Intitule { get; set; } = string.Empty;
        public string TypeCarte { get; set; } = string.Empty;
        public double SoldeCarte { get; set; }
        public string Operateur { get; set; } = string.Empty;
        public string? Departement { get; set; }
        public string? Direction { get; set; }
        public string? CodeCarte { get; set; }
        public DateTime? DateExpiration { get; set; }
    }

    public class UpdateCarteCarburantDto : CreateCarteCarburantDto { }
}
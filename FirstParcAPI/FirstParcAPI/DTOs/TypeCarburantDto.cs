namespace FirstParcAPI.DTOs
{
    public class TypeCarburantDto
    {
        public string Type { get; set; } = string.Empty;
        public double? PrixLitre { get; set; }
    }

    public class CreateTypeCarburantDto
    {
        public string Type { get; set; } = string.Empty;
        public double? PrixLitre { get; set; }
    }

    public class UpdateTypeCarburantDto
    {
        public string Type { get; set; } = string.Empty;
        public double? PrixLitre { get; set; }
    }
}
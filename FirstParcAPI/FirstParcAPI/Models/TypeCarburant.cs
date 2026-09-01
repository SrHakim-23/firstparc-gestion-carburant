using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("TypesCarburants")]
    public class TypeCarburant
    {
        [Key]
        [MaxLength(50)]
        public string Type { get; set; } = string.Empty;

        [Column(TypeName = "decimal(10,3)")]
        public decimal? PrixLitre { get; set; }

        public bool IsDeleted { get; set; } = false;
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime? UpdatedAt { get; set; }
    }
}
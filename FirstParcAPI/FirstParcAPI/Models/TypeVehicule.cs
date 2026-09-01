using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace FirstParcAPI.Models
{
    [Table("TypesVehicules")]
    public class TypeVehicule
    {
        [Key]
        [MaxLength(100)]
        public string Designation { get; set; } = string.Empty;

        public bool IsDeleted { get; set; } = false;
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime? UpdatedAt { get; set; }
    }
}
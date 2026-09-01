using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface ITypeVehiculeService
    {
        Task<IEnumerable<TypeVehiculeDto>> GetAllTypesVehiculeAsync();
        Task<TypeVehiculeDto?> GetTypeVehiculeByDesignationAsync(string designation);
        Task<TypeVehiculeDto> CreateTypeVehiculeAsync(CreateTypeVehiculeDto createDto);
        Task<TypeVehiculeDto> UpdateTypeVehiculeAsync(string designation, UpdateTypeVehiculeDto updateDto);
        Task<bool> DeleteTypeVehiculeAsync(string designation);
        Task<bool> TypeVehiculeExistsAsync(string designation);
    }
}
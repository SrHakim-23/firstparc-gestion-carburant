using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface IVehiculeService
    {
        Task<IEnumerable<VehiculeDto>> GetAllVehiculesAsync();
        Task<VehiculeDto?> GetVehiculeByImmatriculationAsync(string immatriculation);
        Task<VehiculeDto> CreateVehiculeAsync(CreateVehiculeDto createDto);
        Task<VehiculeDto> UpdateVehiculeAsync(string immatriculation, UpdateVehiculeDto updateDto);
        Task<bool> DeleteVehiculeAsync(string immatriculation);
        Task<bool> VehiculeExistsAsync(string immatriculation);
    }
}
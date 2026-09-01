using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface IMaintenanceService
    {
        Task<IEnumerable<MaintenanceDto>> GetAllMaintenancesAsync();
        Task<MaintenanceDto?> GetMaintenanceByIdAsync(int id);
        Task<MaintenanceDto?> GetMaintenanceByVehiculeAsync(string immatriculation);
        Task<MaintenanceDto> CreateOrUpdateMaintenanceAsync(CreateMaintenanceDto createDto);
        Task<MaintenanceDto> UpdateMaintenanceAsync(int id, UpdateMaintenanceDto updateDto);
        Task<bool> DeleteMaintenanceAsync(int id);
        Task<IEnumerable<AlerteDto>> GetAlertesAsync();
    }
}
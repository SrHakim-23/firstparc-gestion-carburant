using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface IMissionService
    {
        Task<IEnumerable<MissionDto>> GetAllMissionsAsync();
        Task<MissionDto?> GetMissionByIdAsync(int id);
        Task<MissionDto> CreateMissionAsync(CreateMissionDto createDto);
        Task<bool> UpdateMissionStatutAsync(int id, UpdateMissionStatutDto updateDto);
        Task<bool> DeleteMissionAsync(int id);
        string GenerateNumeroMission();
    }
}
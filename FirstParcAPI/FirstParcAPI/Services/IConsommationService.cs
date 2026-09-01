using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface IConsommationService
    {
        Task<IEnumerable<ConsommationDto>> GetAllConsommationsAsync();
        Task<IEnumerable<ConsommationDto>> GetConsommationsByChauffeurAsync(string matricule);
        Task<ConsommationDto?> GetConsommationByIdAsync(int id);
        Task<ConsommationDto> CreateConsommationAsync(CreateConsommationDto createDto);
        Task<ConsommationDto> UpdateConsommationAsync(int id, UpdateConsommationDto updateDto);
        Task<bool> DeleteConsommationAsync(int id);
    }
}
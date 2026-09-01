using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface ITypeCarburantService
    {
        Task<IEnumerable<TypeCarburantDto>> GetAllTypesCarburantAsync();
        Task<TypeCarburantDto?> GetTypeCarburantByIdAsync(string type);
        Task<TypeCarburantDto> CreateTypeCarburantAsync(CreateTypeCarburantDto createDto);
        Task<TypeCarburantDto> UpdateTypeCarburantAsync(string type, UpdateTypeCarburantDto updateDto);
        Task<bool> DeleteTypeCarburantAsync(string type);
        Task<bool> TypeCarburantExistsAsync(string type);
    }
}
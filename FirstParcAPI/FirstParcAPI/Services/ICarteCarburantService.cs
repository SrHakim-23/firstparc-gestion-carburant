using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface ICarteCarburantService
    {
        Task<IEnumerable<CarteCarburantDto>> GetAllCartesAsync();
        Task<CarteCarburantDto?> GetCarteByNumeroAsync(string numeroCarte);
        Task<CarteCarburantDto> CreateCarteAsync(CreateCarteCarburantDto createDto);
        Task<CarteCarburantDto> UpdateCarteAsync(string numeroCarte, UpdateCarteCarburantDto updateDto);
        Task<bool> DeleteCarteAsync(string numeroCarte);
        Task<bool> CarteExistsAsync(string numeroCarte);
    }
}
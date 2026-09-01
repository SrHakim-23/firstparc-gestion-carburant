using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface IChauffeurService
    {
        Task<IEnumerable<ChauffeurDto>> GetAllChauffeursAsync();
        Task<ChauffeurDto?> GetChauffeurByMatriculeAsync(string matricule);
        Task<ChauffeurDto?> GetChauffeurByEmailAsync(string email);
        Task<ChauffeurDto> CreateChauffeurAsync(CreateChauffeurDto createDto);
        Task<ChauffeurDto> UpdateChauffeurAsync(string matricule, UpdateChauffeurDto updateDto);
        Task<bool> DeleteChauffeurAsync(string matricule);
        Task<bool> ChangePasswordAsync(string matricule, string nouveauMotDePasse);
        Task<LoginResponseDto?> LoginAsync(string email, string motDePasse);
        Task<bool> ForgotPasswordAsync(string email);
        Task<bool> ChauffeurExistsAsync(string matricule);
    }
}
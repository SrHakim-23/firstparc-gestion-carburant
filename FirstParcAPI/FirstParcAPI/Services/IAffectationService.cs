using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface IAffectationService
    {
        Task<IEnumerable<AffectationDto>> GetAllAffectationsAsync();
        Task<AffectationDto?> GetAffectationByIdAsync(int id);
        Task<AffectationDto> CreateAffectationAsync(CreateAffectationDto createDto);
        Task<AffectationDto> UpdateAffectationAsync(int id, UpdateAffectationDto updateDto);
        Task<AffectationDto> TerminerAffectationAsync(int id, TerminerAffectationDto terminerDto);
        Task<bool> DeleteAffectationAsync(int id);
        Task<bool> IsVehiculeDisponibleAsync(string immatriculation, DateTime dateDebut, DateTime? dateFin);
        Task<bool> IsChauffeurDisponibleAsync(string matricule, DateTime dateDebut, DateTime? dateFin);
        Task<bool> IsCarteDisponibleAsync(string carteNumero, DateTime dateDebut, DateTime? dateFin);
    }
}
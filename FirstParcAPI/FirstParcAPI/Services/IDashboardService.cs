using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public interface IDashboardService
    {
        Task<ConsommationDashboardDto> GetConsommationDashboardAsync(int? annee, int? mois);
    }
}
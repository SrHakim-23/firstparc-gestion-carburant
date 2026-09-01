using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class DashboardService : IDashboardService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public DashboardService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<ConsommationDashboardDto> GetConsommationDashboardAsync(int? annee, int? mois)
        {
            try
            {
                var today = DateTime.UtcNow;
                var anneeCible = annee ?? today.Year;
                var moisCible = mois ?? today.Month;

                Console.WriteLine($"=== Dashboard Query ===");
                Console.WriteLine($"Année: {anneeCible}, Mois: {moisCible}");

                // Requête de base
                var query = _context.Consommations
                    .Include(c => c.Vehicule)
                    .Include(c => c.Chauffeur)
                    .Where(c => !c.IsDeleted && c.DateOperation.Year == anneeCible);

                if (mois.HasValue)
                {
                    query = query.Where(c => c.DateOperation.Month == moisCible);
                }

                var consommations = await query.ToListAsync();
                
                Console.WriteLine($"Consommations trouvées: {consommations.Count}");

                // Si aucune consommation, retourner des valeurs par défaut
                if (!consommations.Any())
                {
                    Console.WriteLine("Aucune consommation trouvée");
                    return new ConsommationDashboardDto
                    {
                        Annee = anneeCible,
                        Mois = moisCible,
                        TotalLitres = 0,
                        TotalMontant = 0,
                        NombreOperations = 0,
                        ConsommationMoyenne = 0,
                        MonthlyConsommation = new List<MonthlyConsommationDto>(),
                        TopVehicules = new List<VehiculeConsommationDto>(),
                        TopChauffeurs = new List<ChauffeurConsommationDto>(),
                        PrixRevientKilometrique = new List<PrixRevientKilometriqueDto>()
                    };
                }

                // KPIs
                var totalLitres = consommations.Sum(c => c.Quantite);
                var totalMontant = consommations.Sum(c => c.MontantTotal ?? 0);
                var nombreOperations = consommations.Count;
                var totalLitresGlobaux = consommations.Sum(c => c.Quantite);
                var totalKilometrageGlobal = consommations.Sum(c => c.Kilometrage);

                var consoMoyenne = totalKilometrageGlobal > 0
                    ? (totalLitresGlobaux * 100) / totalKilometrageGlobal
                    : 0;
                // Consommation par mois
                var monthlyData = new List<MonthlyConsommationDto>();
                for (int i = 1; i <= 12; i++)
                {
                    var consoMois = consommations.Where(c => c.DateOperation.Month == i).ToList();
                    monthlyData.Add(new MonthlyConsommationDto
                    {
                        Mois = i,
                        NomMois = new DateTime(anneeCible, i, 1).ToString("MMMM"),
                        Litres = consoMois.Sum(c => c.Quantite),
                        Montant = consoMois.Sum(c => c.MontantTotal ?? 0)
                    });
                }

                // Top véhicules
                var topVehicules = consommations
                    .GroupBy(c => new { c.VehiculeImmatriculation, c.Vehicule?.MarqueVehicule, c.Vehicule?.TypeVehicule })
                    .Select(g => new VehiculeConsommationDto
                    {
                        Immatriculation = g.Key.VehiculeImmatriculation,
                        Libelle = $"{g.Key.MarqueVehicule} {g.Key.TypeVehicule}",
                        Litres = g.Sum(c => c.Quantite),
                        Montant = g.Sum(c => c.MontantTotal ?? 0)
                    })
                    .OrderByDescending(g => g.Litres)
                    .Take(5)
                    .ToList();

                // Top chauffeurs
                var topChauffeurs = consommations
                    .GroupBy(c => new { c.ChauffeurMatricule, c.Chauffeur?.Prenom, c.Chauffeur?.Nom })
                    .Select(g => new ChauffeurConsommationDto
                    {
                        Matricule = g.Key.ChauffeurMatricule,
                        NomComplet = $"{g.Key.Prenom} {g.Key.Nom}",
                        Litres = g.Sum(c => c.Quantite),
                        Montant = g.Sum(c => c.MontantTotal ?? 0)
                    })
                    .OrderByDescending(g => g.Litres)
                    .Take(5)
                    .ToList();

                var prixRevientKilometrique = consommations
                    .Where(c => c.Vehicule != null && c.Kilometrage > 0)
                    .GroupBy(c => c.VehiculeImmatriculation)
                    .Select(g => new PrixRevientKilometriqueDto
                    {
                        VehiculeImmatriculation = g.Key,
                        TotalKilometrage = g.Sum(c => c.Kilometrage),
                        TotalCarburant = g.Sum(c => c.MontantTotal ?? 0),
                        PrixRevient = g.Sum(c => c.Kilometrage) > 0 
                            ? Math.Round(g.Sum(c => c.MontantTotal ?? 0) / g.Sum(c => c.Kilometrage), 3)
                            : 0
                    })
                    .OrderBy(p => p.PrixRevient)
                    .ToList();

                return new ConsommationDashboardDto
                {
                    Annee = anneeCible,
                    Mois = moisCible,
                    TotalLitres = Math.Round(totalLitres, 2),
                    TotalMontant = Math.Round(totalMontant, 2),
                    NombreOperations = nombreOperations,
                    ConsommationMoyenne = Math.Round(consoMoyenne, 2),
                    MonthlyConsommation = monthlyData,
                    TopVehicules = topVehicules,
                    TopChauffeurs = topChauffeurs,
                    PrixRevientKilometrique = prixRevientKilometrique
                };
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ Erreur DashboardService: {ex.Message}");
                Console.WriteLine($"Stack: {ex.StackTrace}");
                throw;
            }
        }
    }
}
using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class MaintenanceService : IMaintenanceService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public MaintenanceService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<MaintenanceDto>> GetAllMaintenancesAsync()
        {
            var maintenances = await _context.Maintenances
                .Include(m => m.Vehicule)
                .Where(m => !m.IsDeleted)
                .OrderBy(m => m.VehiculeImmatriculation)
                .ToListAsync();

            return _mapper.Map<IEnumerable<MaintenanceDto>>(maintenances);
        }

        public async Task<MaintenanceDto?> GetMaintenanceByIdAsync(int id)
        {
            var maintenance = await _context.Maintenances
                .Include(m => m.Vehicule)
                .FirstOrDefaultAsync(m => m.Id == id && !m.IsDeleted);

            return maintenance == null ? null : _mapper.Map<MaintenanceDto>(maintenance);
        }

        public async Task<MaintenanceDto?> GetMaintenanceByVehiculeAsync(string immatriculation)
        {
            var maintenance = await _context.Maintenances
                .Include(m => m.Vehicule)
                .FirstOrDefaultAsync(m => m.VehiculeImmatriculation == immatriculation && !m.IsDeleted);

            return maintenance == null ? null : _mapper.Map<MaintenanceDto>(maintenance);
        }

        public async Task<MaintenanceDto> CreateOrUpdateMaintenanceAsync(CreateMaintenanceDto createDto)
        {
            var existing = await _context.Maintenances
                .FirstOrDefaultAsync(m => m.VehiculeImmatriculation == createDto.VehiculeImmatriculation && !m.IsDeleted);

            if (existing != null)
            {
                // Update existing
                _mapper.Map(createDto, existing);
                existing.UpdatedAt = DateTime.UtcNow;
                await _context.SaveChangesAsync();
                return await GetMaintenanceByVehiculeAsync(createDto.VehiculeImmatriculation) ?? _mapper.Map<MaintenanceDto>(existing);
            }
            else
            {
                // Create new
                var maintenance = _mapper.Map<Maintenance>(createDto);
                maintenance.CreatedAt = DateTime.UtcNow;
                _context.Maintenances.Add(maintenance);
                await _context.SaveChangesAsync();
                return _mapper.Map<MaintenanceDto>(maintenance);
            }
        }

        public async Task<MaintenanceDto> UpdateMaintenanceAsync(int id, UpdateMaintenanceDto updateDto)
        {
            var maintenance = await _context.Maintenances
                .FirstOrDefaultAsync(m => m.Id == id && !m.IsDeleted);

            if (maintenance == null)
                throw new InvalidOperationException("Maintenance non trouvée");

            _mapper.Map(updateDto, maintenance);
            maintenance.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return _mapper.Map<MaintenanceDto>(maintenance);
        }

        public async Task<bool> DeleteMaintenanceAsync(int id)
        {
            var maintenance = await _context.Maintenances.FindAsync(id);
            if (maintenance == null) return false;

            maintenance.IsDeleted = true;
            maintenance.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<IEnumerable<AlerteDto>> GetAlertesAsync()
        {
            var alertes = new List<AlerteDto>();
            var today = DateTime.UtcNow.Date;
            var maintenances = await _context.Maintenances
                .Include(m => m.Vehicule)
                .Where(m => !m.IsDeleted)
                .ToListAsync();

            foreach (var m in maintenances)
            {
                var vehiculeLibelle = $"{m.Vehicule?.MarqueVehicule} {m.Vehicule?.TypeVehicule}";

                // Alerte Assurance
                if (m.DateExpirationAssurance.HasValue)
                {
                    var joursRestants = (m.DateExpirationAssurance.Value - today).Days;
                    if (joursRestants <= 7)
                    {
                        alertes.Add(new AlerteDto
                        {
                            Id = m.Id,
                            Type = "Assurance",
                            Message = $"Assurance du véhicule {m.VehiculeImmatriculation} expire dans {joursRestants} jour(s)",
                            Niveau = joursRestants <= 3 ? "Danger" : "Warning",
                            DateAlerte = DateTime.UtcNow,
                            VehiculeImmatriculation = m.VehiculeImmatriculation,
                            VehiculeLibelle = vehiculeLibelle
                        });
                    }
                }

                // Alerte Vignette
                if (m.DateExpirationVignette.HasValue)
                {
                    var joursRestants = (m.DateExpirationVignette.Value - today).Days;
                    if (joursRestants <= 7)
                    {
                        alertes.Add(new AlerteDto
                        {
                            Id = m.Id,
                            Type = "Vignette",
                            Message = $"Vignette du véhicule {m.VehiculeImmatriculation} expire dans {joursRestants} jour(s)",
                            Niveau = joursRestants <= 3 ? "Danger" : "Warning",
                            DateAlerte = DateTime.UtcNow,
                            VehiculeImmatriculation = m.VehiculeImmatriculation,
                            VehiculeLibelle = vehiculeLibelle
                        });
                    }
                }

                // Alerte Visite Technique
                if (m.DateExpirationVisiteTechnique.HasValue)
                {
                    var joursRestants = (m.DateExpirationVisiteTechnique.Value - today).Days;
                    if (joursRestants <= 30)
                    {
                        alertes.Add(new AlerteDto
                        {
                            Id = m.Id,
                            Type = "Visite Technique",
                            Message = $"Visite technique du véhicule {m.VehiculeImmatriculation} expire dans {joursRestants} jour(s)",
                            Niveau = joursRestants <= 7 ? "Danger" : joursRestants <= 15 ? "Warning" : "Info",
                            DateAlerte = DateTime.UtcNow,
                            VehiculeImmatriculation = m.VehiculeImmatriculation,
                            VehiculeLibelle = vehiculeLibelle
                        });
                    }
                }

                // Alerte Vidange
                if (m.KilometrageDernierVidange.HasValue && m.IntervalleVidangeKm.HasValue && m.Vehicule != null)
                {
                    var kmParcourus = m.Vehicule.KilometrageActuel - m.KilometrageDernierVidange.Value;
                    var kmRestants = m.IntervalleVidangeKm.Value - kmParcourus;
                    
                    if (kmRestants <= 0)
                    {
                        alertes.Add(new AlerteDto
                        {
                            Id = m.Id,
                            Type = "Vidange",
                            Message = $"Vidange du véhicule {m.VehiculeImmatriculation} est due (dépassé de {Math.Abs(kmRestants)} km)",
                            Niveau = "Danger",
                            DateAlerte = DateTime.UtcNow,
                            VehiculeImmatriculation = m.VehiculeImmatriculation,
                            VehiculeLibelle = vehiculeLibelle
                        });
                    }
                    else if (kmRestants <= 1000)
                    {
                        alertes.Add(new AlerteDto
                        {
                            Id = m.Id,
                            Type = "Vidange",
                            Message = $"Vidange du véhicule {m.VehiculeImmatriculation} dans {kmRestants} km",
                            Niveau = kmRestants <= 500 ? "Warning" : "Info",
                            DateAlerte = DateTime.UtcNow,
                            VehiculeImmatriculation = m.VehiculeImmatriculation,
                            VehiculeLibelle = vehiculeLibelle
                        });
                    }
                }

                // Alerte Pneu
                if (m.KilometrageDernierPneu.HasValue && m.IntervallePneuKm.HasValue && m.Vehicule != null)
                {
                    var kmParcourus = m.Vehicule.KilometrageActuel - m.KilometrageDernierPneu.Value;
                    var kmRestants = m.IntervallePneuKm.Value - kmParcourus;
                    
                    if (kmRestants <= 0)
                    {
                        alertes.Add(new AlerteDto
                        {
                            Id = m.Id,
                            Type = "Pneu",
                            Message = $"Changement des pneus du véhicule {m.VehiculeImmatriculation} est dû (dépassé de {Math.Abs(kmRestants)} km)",
                            Niveau = "Danger",
                            DateAlerte = DateTime.UtcNow,
                            VehiculeImmatriculation = m.VehiculeImmatriculation,
                            VehiculeLibelle = vehiculeLibelle
                        });
                    }
                    else if (kmRestants <= 5000)
                    {
                        alertes.Add(new AlerteDto
                        {
                            Id = m.Id,
                            Type = "Pneu",
                            Message = $"Changement des pneus du véhicule {m.VehiculeImmatriculation} dans {kmRestants} km",
                            Niveau = kmRestants <= 2000 ? "Warning" : "Info",
                            DateAlerte = DateTime.UtcNow,
                            VehiculeImmatriculation = m.VehiculeImmatriculation,
                            VehiculeLibelle = vehiculeLibelle
                        });
                    }
                }
            }

            // Alerte surconsommation
            await AddSurconsommationAlertes(alertes);
            
            return alertes.OrderBy(a => a.Niveau == "Danger" ? 1 : a.Niveau == "Warning" ? 2 : 3).ToList();
        }

        private async Task AddSurconsommationAlertes(List<AlerteDto> alertes)
{
        try
        {
            Console.WriteLine("=== DÉBUT AddSurconsommationAlertes ===");
        
            var consommations = await _context.Consommations
                .Include(c => c.Vehicule)
                .Where(c => !c.IsDeleted)  
                .OrderBy(c => c.VehiculeImmatriculation)
                .ThenBy(c => c.DateOperation)
                .ToListAsync();
        
            Console.WriteLine($"📊 Consommations trouvées: {consommations.Count}");
        
            // Afficher chaque consommation pour déboguer
            foreach (var c in consommations)
            {
                Console.WriteLine($"  - {c.Id}: Veh={c.VehiculeImmatriculation}, Km={c.Kilometrage}, Q={c.Quantite}L");
            }

            var groupedByVehicule = consommations.GroupBy(c => c.VehiculeImmatriculation);
            Console.WriteLine($"🚗 Groupes de véhicules: {groupedByVehicule.Count()}");

            foreach (var group in groupedByVehicule)
            {
                var consoList = group.OrderBy(c => c.DateOperation).ToList();
                var vehicule = consoList.First().Vehicule;
            
                Console.WriteLine($"\n🔍 Véhicule: {group.Key}");
                Console.WriteLine($"   Consommation moyenne: {vehicule?.ConsommationMoyenne}");
            
                if (vehicule == null || !vehicule.ConsommationMoyenne.HasValue)
                {
                    Console.WriteLine($"   ⚠️ Pas de consommation moyenne pour ce véhicule");
                    continue;
                }
        
                double consoMoyenne = (double)vehicule.ConsommationMoyenne.Value;
                Console.WriteLine($"   Conso moyenne: {consoMoyenne} L/100km");
        
                for (int i = 1; i < consoList.Count; i++)
                {
                    var consoPrecedente = consoList[i - 1];
                    var consoActuelle = consoList[i];
            
                    int kmParcourus = consoActuelle.Kilometrage - consoPrecedente.Kilometrage;
                    Console.WriteLine($"   Trajet {i}: {consoPrecedente.Kilometrage}km -> {consoActuelle.Kilometrage}km = {kmParcourus}km");
                    Console.WriteLine($"     Quantité: {consoActuelle.Quantite}L");
            
                    if (kmParcourus > 0)
                    {
                        double consoReelle = (consoActuelle.Quantite / kmParcourus) * 100;
                        Console.WriteLine($"     Conso réelle: {consoReelle:F2} L/100km");
                
                        if (consoReelle > consoMoyenne * 1.2)
                        {
                            var pourcentage = ((consoReelle - consoMoyenne) / consoMoyenne) * 100;
                            Console.WriteLine($"     ⚠️ ALERTE! +{pourcentage:F0}%");
                        
                            alertes.Add(new AlerteDto
                            {
                                Id = consoActuelle.Id,
                                Type = "Surconsommation",
                                Message = $"Surconsommation sur {vehicule.Immatriculation}: {consoReelle:F1} L/100km (moyenne: {consoMoyenne:F1} L/100km, +{pourcentage:F0}%)",
                                Niveau = pourcentage > 30 ? "Danger" : "Warning",
                                DateAlerte = DateTime.UtcNow,
                                VehiculeImmatriculation = vehicule.Immatriculation,
                                VehiculeLibelle = $"{vehicule.MarqueVehicule} {vehicule.TypeVehicule}"
                            });
                        }
                    }
                    else
                    {
                        Console.WriteLine($"     ⚠️ kmParcourus <= 0, ignoré");
                    }
                }
            }
        
            Console.WriteLine($"\n✅ Alertes surconsommation générées: {alertes.Count(a => a.Type == "Surconsommation")}");
            Console.WriteLine("=== FIN AddSurconsommationAlertes ===");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ ERREUR: {ex.Message}");
                Console.WriteLine($"Stack: {ex.StackTrace}");
            }
        }
    }
}
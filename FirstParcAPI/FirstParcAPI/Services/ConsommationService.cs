using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class ConsommationService : IConsommationService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public ConsommationService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<ConsommationDto>> GetAllConsommationsAsync()
        {
            var consommations = await _context.Consommations
                .Include(c => c.Chauffeur)
                .Include(c => c.Vehicule)
                .Where(c => !c.IsDeleted)
                .OrderByDescending(c => c.DateOperation)
                .ToListAsync();

            return _mapper.Map<IEnumerable<ConsommationDto>>(consommations);
        }

        public async Task<IEnumerable<ConsommationDto>> GetConsommationsByChauffeurAsync(string matricule)
        {
            var consommations = await _context.Consommations
                .Include(c => c.Chauffeur)
                .Include(c => c.Vehicule)
                .Where(c => c.ChauffeurMatricule == matricule && !c.IsDeleted)
                .OrderByDescending(c => c.DateOperation)
                .ToListAsync();

            return _mapper.Map<IEnumerable<ConsommationDto>>(consommations);
        }

        public async Task<ConsommationDto?> GetConsommationByIdAsync(int id)
        {
            var consommation = await _context.Consommations
                .Include(c => c.Chauffeur)
                .Include(c => c.Vehicule)
                .FirstOrDefaultAsync(c => c.Id == id && !c.IsDeleted);

            return consommation == null ? null : _mapper.Map<ConsommationDto>(consommation);
        }

        public async Task<ConsommationDto> CreateConsommationAsync(CreateConsommationDto createDto)
        {
            // Vérifier si le chauffeur existe
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Matricule == createDto.ChauffeurMatricule && !c.IsDeleted);
            
            if (chauffeur == null)
                throw new InvalidOperationException($"Chauffeur avec le matricule {createDto.ChauffeurMatricule} non trouvé.");

            // Vérifier si le véhicule existe
            var vehicule = await _context.Vehicules
                .FirstOrDefaultAsync(v => v.Immatriculation == createDto.VehiculeImmatriculation && !v.IsDeleted);
            
            if (vehicule == null)
                throw new InvalidOperationException($"Véhicule avec l'immatriculation {createDto.VehiculeImmatriculation} non trouvé.");

            // Récupérer l'affectation active du chauffeur (optionnel - si carte carburant)
            var affectationActive = await _context.Affectations
                .FirstOrDefaultAsync(a => a.ChauffeurMatricule == createDto.ChauffeurMatricule 
                    && a.Statut == "En cours"
                    && !a.IsDeleted);
            
            // Vérifier la carte carburant si affectation existe
            if (affectationActive != null && !string.IsNullOrEmpty(affectationActive.CarteNumero))
            {
                var carteCarburant = await _context.CartesCarburant
                    .FirstOrDefaultAsync(c => c.NumeroCarte == affectationActive.CarteNumero && !c.IsDeleted);
                
                if (carteCarburant != null)
                {
                    double montantTotal = createDto.Quantite * (createDto.PrixUnitaire ?? 0);
                    if (carteCarburant.SoldeCarte < montantTotal)
                        throw new InvalidOperationException($"Solde insuffisant. Solde actuel: {carteCarburant.SoldeCarte:F2} TND");
                    
                    carteCarburant.SoldeCarte -= montantTotal;
                    carteCarburant.UpdatedAt = DateTime.UtcNow;
                }
            }

            var consommation = _mapper.Map<Consommation>(createDto);
            
            // Convertir la date en UTC
            if (consommation.DateOperation.Kind != DateTimeKind.Utc)
            {
                consommation.DateOperation = DateTime.SpecifyKind(consommation.DateOperation, DateTimeKind.Utc);
            }
            
            if (consommation.PrixUnitaire.HasValue)
            {
                consommation.MontantTotal = consommation.Quantite * consommation.PrixUnitaire.Value;
            }
            
            consommation.CreatedAt = DateTime.UtcNow;

            _context.Consommations.Add(consommation);
            await _context.SaveChangesAsync();

            return await GetConsommationByIdAsync(consommation.Id) ?? _mapper.Map<ConsommationDto>(consommation);
        }

        public async Task<ConsommationDto> UpdateConsommationAsync(int id, UpdateConsommationDto updateDto)
        {
            var consommation = await _context.Consommations
                .FirstOrDefaultAsync(c => c.Id == id && !c.IsDeleted);

            if (consommation == null)
                throw new InvalidOperationException("Consommation non trouvée.");

            _mapper.Map(updateDto, consommation);
            if (consommation.PrixUnitaire.HasValue)
            {
                consommation.MontantTotal = consommation.Quantite * consommation.PrixUnitaire.Value;
            }
            consommation.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return await GetConsommationByIdAsync(id) ?? _mapper.Map<ConsommationDto>(consommation);
        }

        public async Task<bool> DeleteConsommationAsync(int id)
        {
            var consommation = await _context.Consommations.FindAsync(id);
            if (consommation == null)
                return false;

            consommation.IsDeleted = true;
            consommation.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }
    }
}
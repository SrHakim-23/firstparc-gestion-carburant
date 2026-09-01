using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class AffectationService : IAffectationService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public AffectationService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<AffectationDto>> GetAllAffectationsAsync()
        {
            var affectations = await _context.Affectations
                .Include(a => a.Chauffeur)
                .Include(a => a.Vehicule)
                .Include(a => a.Carte)
                .Where(a => !a.IsDeleted)
                .OrderByDescending(a => a.DateDebut)
                .ToListAsync();

            return _mapper.Map<IEnumerable<AffectationDto>>(affectations);
        }

        public async Task<AffectationDto?> GetAffectationByIdAsync(int id)
        {
            var affectation = await _context.Affectations
                .Include(a => a.Chauffeur)
                .Include(a => a.Vehicule)
                .Include(a => a.Carte)
                .FirstOrDefaultAsync(a => a.Id == id && !a.IsDeleted);

            return affectation == null ? null : _mapper.Map<AffectationDto>(affectation);
        }

        public async Task<AffectationDto> CreateAffectationAsync(CreateAffectationDto createDto)
        {
            // Vérifier si le chauffeur existe
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Matricule == createDto.ChauffeurMatricule && !c.IsDeleted);
            
            if (chauffeur == null)
                throw new InvalidOperationException($"Chauffeur avec le matricule {createDto.ChauffeurMatricule} non trouvé.");

            if (chauffeur.Statut != "Actif")
                throw new InvalidOperationException("Le chauffeur n'est pas actif.");

            // Vérifier si le véhicule existe
            var vehicule = await _context.Vehicules
                .FirstOrDefaultAsync(v => v.Immatriculation == createDto.VehiculeImmatriculation && !v.IsDeleted);
            
            if (vehicule == null)
                throw new InvalidOperationException($"Véhicule avec l'immatriculation {createDto.VehiculeImmatriculation} non trouvé.");

            if (vehicule.Statut != "En service")
                throw new InvalidOperationException("Le véhicule n'est pas en service.");

            // Vérifier la disponibilité du véhicule
            var vehiculeDisponible = await IsVehiculeDisponibleAsync(createDto.VehiculeImmatriculation, createDto.DateDebut, createDto.DateFin);
            if (!vehiculeDisponible)
                throw new InvalidOperationException("Le véhicule n'est pas disponible sur cette période.");

            // Vérifier la disponibilité du chauffeur
            var chauffeurDisponible = await IsChauffeurDisponibleAsync(createDto.ChauffeurMatricule, createDto.DateDebut, createDto.DateFin);
            if (!chauffeurDisponible)
                throw new InvalidOperationException("Le chauffeur n'est pas disponible sur cette période.");

            // Vérifier la carte (si fournie)
            if (!string.IsNullOrEmpty(createDto.CarteNumero))
            {
                var carte = await _context.CartesCarburant
                    .FirstOrDefaultAsync(c => c.NumeroCarte == createDto.CarteNumero && !c.IsDeleted);
                
                if (carte == null)
                    throw new InvalidOperationException($"Carte avec le numéro {createDto.CarteNumero} non trouvée.");

                if (carte.SoldeCarte <= 0)
                    throw new InvalidOperationException("La carte carburant n'a pas de solde suffisant.");

                var carteDisponible = await IsCarteDisponibleAsync(createDto.CarteNumero, createDto.DateDebut, createDto.DateFin);
                if (!carteDisponible)
                    throw new InvalidOperationException("La carte carburant n'est pas disponible sur cette période.");
            }

            var affectation = _mapper.Map<Affectation>(createDto);
            affectation.Statut = "En cours";
            affectation.CreatedAt = DateTime.UtcNow;

            _context.Affectations.Add(affectation);
            await _context.SaveChangesAsync();

            // Mettre à jour le kilométrage du véhicule
            vehicule.KilometrageActuel = createDto.KilometrageDepart;
            await _context.SaveChangesAsync();

            return await GetAffectationByIdAsync(affectation.Id) ?? _mapper.Map<AffectationDto>(affectation);
        }

        public async Task<AffectationDto> UpdateAffectationAsync(int id, UpdateAffectationDto updateDto)
        {
            var affectation = await _context.Affectations
                .FirstOrDefaultAsync(a => a.Id == id && !a.IsDeleted);

            if (affectation == null)
                throw new InvalidOperationException("Affectation non trouvée.");

            if (affectation.Statut == "Terminée")
                throw new InvalidOperationException("Impossible de modifier une affectation terminée.");

            _mapper.Map(updateDto, affectation);
            affectation.UpdatedAt = DateTime.UtcNow;

            if (updateDto.DateFin.HasValue && updateDto.DateFin.Value < DateTime.Now.Date)
            {
                affectation.Statut = "Terminée";
            }

            await _context.SaveChangesAsync();

            return await GetAffectationByIdAsync(id) ?? _mapper.Map<AffectationDto>(affectation);
        }

        public async Task<AffectationDto> TerminerAffectationAsync(int id, TerminerAffectationDto terminerDto)
        {
            var affectation = await _context.Affectations
                .FirstOrDefaultAsync(a => a.Id == id && !a.IsDeleted);

            if (affectation == null)
                throw new InvalidOperationException("Affectation non trouvée.");

            if (affectation.Statut == "Terminée")
                throw new InvalidOperationException("L'affectation est déjà terminée.");

            affectation.DateFin = terminerDto.DateFin;
            affectation.Statut = "Terminée";
            affectation.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return await GetAffectationByIdAsync(id) ?? _mapper.Map<AffectationDto>(affectation);
        }

        public async Task<bool> DeleteAffectationAsync(int id)
        {
            var affectation = await _context.Affectations.FindAsync(id);
            if (affectation == null)
                return false;

            affectation.IsDeleted = true;
            affectation.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<bool> IsVehiculeDisponibleAsync(string immatriculation, DateTime dateDebut, DateTime? dateFin)
        {
            var query = _context.Affectations
                .Where(a => a.VehiculeImmatriculation == immatriculation && !a.IsDeleted && a.Statut == "En cours");

            if (dateFin.HasValue)
            {
                query = query.Where(a => a.DateDebut <= dateFin.Value && (!a.DateFin.HasValue || a.DateFin >= dateDebut));
            }
            else
            {
                query = query.Where(a => a.DateDebut <= dateDebut && (!a.DateFin.HasValue || a.DateFin >= dateDebut));
            }

            return !await query.AnyAsync();
        }

        public async Task<bool> IsChauffeurDisponibleAsync(string matricule, DateTime dateDebut, DateTime? dateFin)
        {
            var query = _context.Affectations
                .Where(a => a.ChauffeurMatricule == matricule && !a.IsDeleted && a.Statut == "En cours");

            if (dateFin.HasValue)
            {
                query = query.Where(a => a.DateDebut <= dateFin.Value && (!a.DateFin.HasValue || a.DateFin >= dateDebut));
            }
            else
            {
                query = query.Where(a => a.DateDebut <= dateDebut && (!a.DateFin.HasValue || a.DateFin >= dateDebut));
            }

            return !await query.AnyAsync();
        }

        public async Task<bool> IsCarteDisponibleAsync(string carteNumero, DateTime dateDebut, DateTime? dateFin)
        {
            var query = _context.Affectations
                .Where(a => a.CarteNumero == carteNumero && !a.IsDeleted && a.Statut == "En cours");

            if (dateFin.HasValue)
            {
                query = query.Where(a => a.DateDebut <= dateFin.Value && (!a.DateFin.HasValue || a.DateFin >= dateDebut));
            }
            else
            {
                query = query.Where(a => a.DateDebut <= dateDebut && (!a.DateFin.HasValue || a.DateFin >= dateDebut));
            }

            return !await query.AnyAsync();
        }
    }
}
using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class MissionService : IMissionService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public MissionService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<MissionDto>> GetAllMissionsAsync()
        {
            var missions = await _context.Missions
                .Include(m => m.Chauffeur)
                .Include(m => m.Vehicule)
                .Where(m => !m.IsDeleted)
                .OrderByDescending(m => m.DateMission)
                .ToListAsync();

            return _mapper.Map<IEnumerable<MissionDto>>(missions);
        }

        public async Task<MissionDto?> GetMissionByIdAsync(int id)
        {
            var mission = await _context.Missions
                .Include(m => m.Chauffeur)
                .Include(m => m.Vehicule)
                .FirstOrDefaultAsync(m => m.Id == id && !m.IsDeleted);

            return mission == null ? null : _mapper.Map<MissionDto>(mission);
        }

        public async Task<MissionDto> CreateMissionAsync(CreateMissionDto createDto)
        {
            // Vérifier si le chauffeur existe
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Matricule == createDto.ChauffeurMatricule && !c.IsDeleted);
            
            if (chauffeur == null)
                throw new InvalidOperationException("Chauffeur non trouvé.");

            // Récupérer l'affectation active du chauffeur
            var affectationActive = await _context.Affectations
                .FirstOrDefaultAsync(a => a.ChauffeurMatricule == createDto.ChauffeurMatricule 
                    && !a.IsDeleted 
                    && a.Statut == "En cours");
            
            if (affectationActive == null)
                throw new InvalidOperationException("Ce chauffeur n'a pas d'affectation active.");

            // Récupérer le véhicule depuis l'affectation
            var vehicule = await _context.Vehicules
                .FirstOrDefaultAsync(v => v.Immatriculation == affectationActive.VehiculeImmatriculation && !v.IsDeleted);
            
            if (vehicule == null)
                throw new InvalidOperationException("Véhicule non trouvé.");

            // Générer le numéro de mission
            var numeroMission = GenerateNumeroMission();

            var mission = _mapper.Map<Mission>(createDto);
            mission.NumeroMission = numeroMission;
            mission.VehiculeImmatriculation = vehicule.Immatriculation;
            mission.Statut = "Planifiée";
            mission.CreatedAt = DateTime.UtcNow;

            _context.Missions.Add(mission);
            await _context.SaveChangesAsync();

            return await GetMissionByIdAsync(mission.Id) ?? _mapper.Map<MissionDto>(mission);
        }

        public async Task<bool> UpdateMissionStatutAsync(int id, UpdateMissionStatutDto updateDto)
        {
            var mission = await _context.Missions
                .FirstOrDefaultAsync(m => m.Id == id && !m.IsDeleted);

            if (mission == null)
                return false;

            mission.Statut = updateDto.Statut;
            mission.DateDepartReel = updateDto.DateDepartReel;
            mission.DateArriveeReelle = updateDto.DateArriveeReelle;
            mission.KilometrageArrivee = updateDto.KilometrageArrivee;
            mission.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<bool> DeleteMissionAsync(int id)
        {
            var mission = await _context.Missions
                .FirstOrDefaultAsync(m => m.Id == id && !m.IsDeleted);

            if (mission == null)
                return false;

            mission.IsDeleted = true;
            mission.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public string GenerateNumeroMission()
        {
            var year = DateTime.Now.Year;
            var month = DateTime.Now.Month;
            
            var lastMission = _context.Missions
                .Where(m => m.NumeroMission.StartsWith($"M-{year}-{month:D2}"))
                .OrderByDescending(m => m.Id)
                .FirstOrDefault();

            int nextNumber = 1;
            if (lastMission != null)
            {
                var parts = lastMission.NumeroMission.Split('-');
                if (parts.Length == 4 && int.TryParse(parts[3], out int lastNum))
                {
                    nextNumber = lastNum + 1;
                }
            }

            return $"M-{year}-{month:D2}-{nextNumber:D3}";
        }
    }
}
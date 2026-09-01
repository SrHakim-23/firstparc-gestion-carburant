using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class VehiculeService : IVehiculeService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public VehiculeService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<VehiculeDto>> GetAllVehiculesAsync()
        {
            var vehicules = await _context.Vehicules
                .Where(v => !v.IsDeleted)
                .OrderBy(v => v.Immatriculation)
                .ToListAsync();

            return _mapper.Map<IEnumerable<VehiculeDto>>(vehicules);
        }

        public async Task<VehiculeDto?> GetVehiculeByImmatriculationAsync(string immatriculation)
        {
            var vehicule = await _context.Vehicules
                .FirstOrDefaultAsync(v => v.Immatriculation == immatriculation && !v.IsDeleted);

            return vehicule == null ? null : _mapper.Map<VehiculeDto>(vehicule);
        }

        public async Task<VehiculeDto> CreateVehiculeAsync(CreateVehiculeDto createDto)
        {
            // Vérifier si l'immatriculation existe déjà
            var exists = await _context.Vehicules
                .AnyAsync(v => v.Immatriculation == createDto.Immatriculation);

            if (exists)
                throw new InvalidOperationException($"Le véhicule avec l'immatriculation {createDto.Immatriculation} existe déjà.");

            var vehicule = _mapper.Map<Vehicule>(createDto);
            
            // 🔧 CORRECTION: Convertir la date en UTC
            if (vehicule.DateAchat.Kind != DateTimeKind.Utc)
            {
                vehicule.DateAchat = DateTime.SpecifyKind(vehicule.DateAchat, DateTimeKind.Utc);
            }
            
            vehicule.CreatedAt = DateTime.UtcNow;
            vehicule.IsDeleted = false;

            _context.Vehicules.Add(vehicule);
            await _context.SaveChangesAsync();

            return _mapper.Map<VehiculeDto>(vehicule);
        }

        public async Task<VehiculeDto> UpdateVehiculeAsync(string immatriculation, UpdateVehiculeDto updateDto)
        {
            var vehicule = await _context.Vehicules
                .FirstOrDefaultAsync(v => v.Immatriculation == immatriculation && !v.IsDeleted);

            if (vehicule == null)
                throw new InvalidOperationException($"Véhicule avec l'immatriculation {immatriculation} non trouvé.");

            _mapper.Map(updateDto, vehicule);
            
            // 🔧 CORRECTION: Convertir la date en UTC
            if (vehicule.DateAchat.Kind != DateTimeKind.Utc)
            {
                vehicule.DateAchat = DateTime.SpecifyKind(vehicule.DateAchat, DateTimeKind.Utc);
            }
            
            vehicule.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return _mapper.Map<VehiculeDto>(vehicule);
        }

        public async Task<bool> DeleteVehiculeAsync(string immatriculation)
        {
            var vehicule = await _context.Vehicules
                .FirstOrDefaultAsync(v => v.Immatriculation == immatriculation && !v.IsDeleted);

            if (vehicule == null)
                return false;

            vehicule.IsDeleted = true;
            vehicule.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<bool> VehiculeExistsAsync(string immatriculation)
        {
            return await _context.Vehicules
                .AnyAsync(v => v.Immatriculation == immatriculation && !v.IsDeleted);
        }
    }
}
using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class TypeVehiculeService : ITypeVehiculeService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public TypeVehiculeService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<TypeVehiculeDto>> GetAllTypesVehiculeAsync()
        {
            var types = await _context.TypesVehicules
                .Where(t => !t.IsDeleted)
                .OrderBy(t => t.Designation)
                .ToListAsync();

            return _mapper.Map<IEnumerable<TypeVehiculeDto>>(types);
        }

        public async Task<TypeVehiculeDto?> GetTypeVehiculeByDesignationAsync(string designation)
        {
            var type = await _context.TypesVehicules
                .FirstOrDefaultAsync(t => t.Designation == designation && !t.IsDeleted);

            return type == null ? null : _mapper.Map<TypeVehiculeDto>(type);
        }

        public async Task<TypeVehiculeDto> CreateTypeVehiculeAsync(CreateTypeVehiculeDto createDto)
        {
            var exists = await _context.TypesVehicules
                .AnyAsync(t => t.Designation == createDto.Designation);

            if (exists)
                throw new InvalidOperationException($"Le type de véhicule '{createDto.Designation}' existe déjà.");

            var type = _mapper.Map<TypeVehicule>(createDto);
            type.CreatedAt = DateTime.UtcNow;
            type.IsDeleted = false;

            _context.TypesVehicules.Add(type);
            await _context.SaveChangesAsync();

            return _mapper.Map<TypeVehiculeDto>(type);
        }

        public async Task<TypeVehiculeDto> UpdateTypeVehiculeAsync(string designation, UpdateTypeVehiculeDto updateDto)
        {
            var type = await _context.TypesVehicules
                .FirstOrDefaultAsync(t => t.Designation == designation && !t.IsDeleted);

            if (type == null)
                throw new InvalidOperationException($"Type de véhicule '{designation}' non trouvé.");

            if (designation != updateDto.Designation)
            {
                var exists = await _context.TypesVehicules
                    .AnyAsync(t => t.Designation == updateDto.Designation && !t.IsDeleted);
                
                if (exists)
                    throw new InvalidOperationException($"Le type de véhicule '{updateDto.Designation}' existe déjà.");
            }

            _mapper.Map(updateDto, type);
            type.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return _mapper.Map<TypeVehiculeDto>(type);
        }

        public async Task<bool> DeleteTypeVehiculeAsync(string designation)
        {
            var type = await _context.TypesVehicules
                .FirstOrDefaultAsync(t => t.Designation == designation && !t.IsDeleted);

            if (type == null)
                return false;

            type.IsDeleted = true;
            type.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<bool> TypeVehiculeExistsAsync(string designation)
        {
            return await _context.TypesVehicules
                .AnyAsync(t => t.Designation == designation && !t.IsDeleted);
        }
    }
}
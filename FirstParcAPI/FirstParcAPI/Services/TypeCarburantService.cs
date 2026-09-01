using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class TypeCarburantService : ITypeCarburantService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public TypeCarburantService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<TypeCarburantDto>> GetAllTypesCarburantAsync()
        {
            var types = await _context.TypesCarburants
                .Where(t => !t.IsDeleted)
                .OrderBy(t => t.Type)
                .ToListAsync();

            return _mapper.Map<IEnumerable<TypeCarburantDto>>(types);
        }

        public async Task<TypeCarburantDto?> GetTypeCarburantByIdAsync(string type)
        {
            var typeCarburant = await _context.TypesCarburants
                .FirstOrDefaultAsync(t => t.Type == type && !t.IsDeleted);

            return typeCarburant == null ? null : _mapper.Map<TypeCarburantDto>(typeCarburant);
        }

        public async Task<TypeCarburantDto> CreateTypeCarburantAsync(CreateTypeCarburantDto createDto)
        {
            // Vérifier si le type existe déjà
            var exists = await _context.TypesCarburants
                .AnyAsync(t => t.Type == createDto.Type);

            if (exists)
                throw new InvalidOperationException($"Le type de carburant '{createDto.Type}' existe déjà.");

            var typeCarburant = _mapper.Map<TypeCarburant>(createDto);
            typeCarburant.CreatedAt = DateTime.UtcNow;
            typeCarburant.IsDeleted = false;

            _context.TypesCarburants.Add(typeCarburant);
            await _context.SaveChangesAsync();

            return _mapper.Map<TypeCarburantDto>(typeCarburant);
        }

        public async Task<TypeCarburantDto> UpdateTypeCarburantAsync(string type, UpdateTypeCarburantDto updateDto)
        {
            var typeCarburant = await _context.TypesCarburants
                .FirstOrDefaultAsync(t => t.Type == type && !t.IsDeleted);

            if (typeCarburant == null)
                throw new InvalidOperationException($"Type de carburant '{type}' non trouvé.");

            // Si le type change, vérifier qu'il n'existe pas déjà
            if (type != updateDto.Type)
            {
                var exists = await _context.TypesCarburants
                    .AnyAsync(t => t.Type == updateDto.Type && !t.IsDeleted);
                
                if (exists)
                    throw new InvalidOperationException($"Le type de carburant '{updateDto.Type}' existe déjà.");
            }

            _mapper.Map(updateDto, typeCarburant);
            typeCarburant.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return _mapper.Map<TypeCarburantDto>(typeCarburant);
        }

        public async Task<bool> DeleteTypeCarburantAsync(string type)
        {
            var typeCarburant = await _context.TypesCarburants
                .FirstOrDefaultAsync(t => t.Type == type && !t.IsDeleted);

            if (typeCarburant == null)
                return false;

            typeCarburant.IsDeleted = true;
            typeCarburant.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<bool> TypeCarburantExistsAsync(string type)
        {
            return await _context.TypesCarburants
                .AnyAsync(t => t.Type == type && !t.IsDeleted);
        }
    }
}
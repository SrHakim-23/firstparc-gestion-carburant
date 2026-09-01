using AutoMapper;
using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Services
{
    public class CarteCarburantService : ICarteCarburantService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;

        public CarteCarburantService(ApplicationDbContext context, IMapper mapper)
        {
            _context = context;
            _mapper = mapper;
        }

        public async Task<IEnumerable<CarteCarburantDto>> GetAllCartesAsync()
        {
            var cartes = await _context.CartesCarburant
                .Where(c => !c.IsDeleted)
                .OrderBy(c => c.NumeroCarte)
                .ToListAsync();

            return _mapper.Map<IEnumerable<CarteCarburantDto>>(cartes);
        }

        public async Task<CarteCarburantDto?> GetCarteByNumeroAsync(string numeroCarte)
        {
            var carte = await _context.CartesCarburant
                .FirstOrDefaultAsync(c => c.NumeroCarte == numeroCarte && !c.IsDeleted);

            return carte == null ? null : _mapper.Map<CarteCarburantDto>(carte);
        }

        public async Task<CarteCarburantDto> CreateCarteAsync(CreateCarteCarburantDto createDto)
        {
            // Vérifier si le numéro de carte existe déjà
            var exists = await _context.CartesCarburant
                .AnyAsync(c => c.NumeroCarte == createDto.NumeroCarte);

            if (exists)
                throw new InvalidOperationException($"La carte avec le numéro {createDto.NumeroCarte} existe déjà.");

            var carte = _mapper.Map<CarteCarburant>(createDto);
            carte.CreatedAt = DateTime.UtcNow;
            carte.IsActive = true;
            carte.IsDeleted = false;

            _context.CartesCarburant.Add(carte);
            await _context.SaveChangesAsync();

            return _mapper.Map<CarteCarburantDto>(carte);
        }

        public async Task<CarteCarburantDto> UpdateCarteAsync(string numeroCarte, UpdateCarteCarburantDto updateDto)
        {
            var carte = await _context.CartesCarburant
                .FirstOrDefaultAsync(c => c.NumeroCarte == numeroCarte && !c.IsDeleted);

            if (carte == null)
                throw new InvalidOperationException($"Carte avec le numéro {numeroCarte} non trouvée.");

            // Si le numéro change, vérifier qu'il n'existe pas déjà
            if (numeroCarte != updateDto.NumeroCarte)
            {
                var exists = await _context.CartesCarburant
                    .AnyAsync(c => c.NumeroCarte == updateDto.NumeroCarte && !c.IsDeleted);
                
                if (exists)
                    throw new InvalidOperationException($"La carte avec le numéro {updateDto.NumeroCarte} existe déjà.");
            }

            _mapper.Map(updateDto, carte);
            carte.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return _mapper.Map<CarteCarburantDto>(carte);
        }

        public async Task<bool> DeleteCarteAsync(string numeroCarte)
        {
            var carte = await _context.CartesCarburant
                .FirstOrDefaultAsync(c => c.NumeroCarte == numeroCarte && !c.IsDeleted);

            if (carte == null)
                return false;

            carte.IsDeleted = true;
            carte.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<bool> CarteExistsAsync(string numeroCarte)
        {
            return await _context.CartesCarburant
                .AnyAsync(c => c.NumeroCarte == numeroCarte && !c.IsDeleted);
        }
    }
}
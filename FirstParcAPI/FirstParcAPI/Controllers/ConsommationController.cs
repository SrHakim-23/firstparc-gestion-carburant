using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class ConsommationController : ControllerBase
{
    private readonly IConsommationService _consommationService;

    public ConsommationController(IConsommationService consommationService)
    {
        _consommationService = consommationService;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<ConsommationDto>>> GetAllConsommations()
    {
        try
        {
            var consommations = await _consommationService.GetAllConsommationsAsync();
            return Ok(consommations);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<ConsommationDto>> GetConsommationById(int id)
    {
        var consommation = await _consommationService.GetConsommationByIdAsync(id);
        if (consommation == null)
            return NotFound();
        return Ok(consommation);
    }

    [HttpPost]
    public async Task<ActionResult<ConsommationDto>> CreateConsommation(CreateConsommationDto createDto)
    {
        try
        {
            Console.WriteLine("=== CREATE CONSOMMATION ===");
            Console.WriteLine($"ChauffeurMatricule: {createDto.ChauffeurMatricule}");
            Console.WriteLine($"VehiculeImmatriculation: {createDto.VehiculeImmatriculation}");
            Console.WriteLine($"DateOperation: {createDto.DateOperation}");
            Console.WriteLine($"Kilometrage: {createDto.Kilometrage}");
            Console.WriteLine($"Quantite: {createDto.Quantite}");
            
            var result = await _consommationService.CreateConsommationAsync(createDto);
            return CreatedAtAction(nameof(GetConsommationById), new { id = result.Id }, result);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ ERREUR: {ex.Message}");
            Console.WriteLine($"Stack: {ex.StackTrace}");
            return StatusCode(500, new { error = ex.Message, inner = ex.InnerException?.Message });
        }
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<ConsommationDto>> UpdateConsommation(int id, UpdateConsommationDto updateDto)
    {
        try
        {
            var result = await _consommationService.UpdateConsommationAsync(id, updateDto);
            return Ok(result);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteConsommation(int id)
    {
        var result = await _consommationService.DeleteConsommationAsync(id);
        if (!result)
            return NotFound();
        return NoContent();
    }
}
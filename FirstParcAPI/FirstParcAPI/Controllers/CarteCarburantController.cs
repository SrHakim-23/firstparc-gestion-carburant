using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/carburants/[controller]")]
[ApiController]
public class CarteCarburantController : ControllerBase
{
    private readonly ICarteCarburantService _carteService;

    public CarteCarburantController(ICarteCarburantService carteService)
    {
        _carteService = carteService;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<CarteCarburantDto>>> GetAllCartes()
    {
        try
        {
            var cartes = await _carteService.GetAllCartesAsync();
            return Ok(cartes);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpGet("{numeroCarte}")]
    public async Task<ActionResult<CarteCarburantDto>> GetCarteByNumero(string numeroCarte)
    {
        try
        {
            var carte = await _carteService.GetCarteByNumeroAsync(numeroCarte);
            if (carte == null)
                return NotFound(new { message = $"Carte avec le numéro {numeroCarte} non trouvée." });
            
            return Ok(carte);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPost]
    public async Task<ActionResult<CarteCarburantDto>> CreateCarte(CreateCarteCarburantDto createDto)
    {
        try
        {
            var carte = await _carteService.CreateCarteAsync(createDto);
            return CreatedAtAction(nameof(GetCarteByNumero), new { numeroCarte = carte.NumeroCarte }, carte);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPut("{numeroCarte}")]
    public async Task<ActionResult<CarteCarburantDto>> UpdateCarte(string numeroCarte, UpdateCarteCarburantDto updateDto)
    {
        try
        {
            var carte = await _carteService.UpdateCarteAsync(numeroCarte, updateDto);
            return Ok(carte);
        }
        catch (InvalidOperationException ex)
        {
            if (ex.Message.Contains("non trouvée"))
                return NotFound(new { error = ex.Message });
            
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpDelete("{numeroCarte}")]
    public async Task<IActionResult> DeleteCarte(string numeroCarte)
    {
        try
        {
            var result = await _carteService.DeleteCarteAsync(numeroCarte);
            if (!result)
                return NotFound(new { message = $"Carte avec le numéro {numeroCarte} non trouvée." });
            
            return NoContent();
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpGet("check/{numeroCarte}")]
    public async Task<ActionResult<bool>> CheckCarteExists(string numeroCarte)
    {
        try
        {
            var exists = await _carteService.CarteExistsAsync(numeroCarte);
            return Ok(new { exists });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }
}
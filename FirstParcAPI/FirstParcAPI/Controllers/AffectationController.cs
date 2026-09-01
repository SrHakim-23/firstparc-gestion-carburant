using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class AffectationController : ControllerBase
{
    private readonly IAffectationService _affectationService;

    public AffectationController(IAffectationService affectationService)
    {
        _affectationService = affectationService;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<AffectationDto>>> GetAllAffectations()
    {
        try
        {
            var affectations = await _affectationService.GetAllAffectationsAsync();
            return Ok(affectations);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<AffectationDto>> GetAffectation(int id)
    {
        try
        {
            var affectation = await _affectationService.GetAffectationByIdAsync(id);
            if (affectation == null)
                return NotFound(new { message = "Affectation non trouvée." });
            
            return Ok(affectation);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPost]
    public async Task<ActionResult<AffectationDto>> CreateAffectation(CreateAffectationDto createDto)
    {
        try
        {
            var affectation = await _affectationService.CreateAffectationAsync(createDto);
            return CreatedAtAction(nameof(GetAffectation), new { id = affectation.Id }, affectation);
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

    [HttpPut("{id}")]
    public async Task<ActionResult<AffectationDto>> UpdateAffectation(int id, UpdateAffectationDto updateDto)
    {
        try
        {
            var affectation = await _affectationService.UpdateAffectationAsync(id, updateDto);
            return Ok(affectation);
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

    [HttpPost("{id}/terminer")]
    public async Task<ActionResult<AffectationDto>> TerminerAffectation(int id, TerminerAffectationDto terminerDto)
    {
        try
        {
            var affectation = await _affectationService.TerminerAffectationAsync(id, terminerDto);
            return Ok(affectation);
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

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteAffectation(int id)
    {
        try
        {
            var result = await _affectationService.DeleteAffectationAsync(id);
            if (!result)
                return NotFound(new { message = "Affectation non trouvée." });
            
            return NoContent();
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpGet("check-vehicule/{immatriculation}")]
    public async Task<ActionResult<bool>> CheckVehiculeDisponible(string immatriculation, DateTime dateDebut, DateTime? dateFin)
    {
        try
        {
            var disponible = await _affectationService.IsVehiculeDisponibleAsync(immatriculation, dateDebut, dateFin);
            return Ok(new { disponible });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpGet("check-chauffeur/{matricule}")]
    public async Task<ActionResult<bool>> CheckChauffeurDisponible(string matricule, DateTime dateDebut, DateTime? dateFin)
    {
        try
        {
            var disponible = await _affectationService.IsChauffeurDisponibleAsync(matricule, dateDebut, dateFin);
            return Ok(new { disponible });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }
}
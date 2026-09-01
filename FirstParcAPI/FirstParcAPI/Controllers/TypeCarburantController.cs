using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class TypesCarburantsController : ControllerBase
{
    private readonly ITypeCarburantService _typeCarburantService;
    private readonly ILogger<TypesCarburantsController> _logger;

    public TypesCarburantsController(
        ITypeCarburantService typeCarburantService,
        ILogger<TypesCarburantsController> logger)
    {
        _typeCarburantService = typeCarburantService;
        _logger = logger;
    }

    // GET: api/achats/types-carburants
    [HttpGet]
    public async Task<ActionResult<IEnumerable<TypeCarburantDto>>> GetTypesCarburant()
    {
        try
        {
            var types = await _typeCarburantService.GetAllTypesCarburantAsync();
            return Ok(types);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la récupération des types de carburant");
            return StatusCode(500, new { error = ex.Message });
        }
    }

    // GET: api/achats/types-carburants/{type}
    [HttpGet("{type}")]
    public async Task<ActionResult<TypeCarburantDto>> GetTypeCarburantById(string type)
    {
        try
        {
            var typeCarburant = await _typeCarburantService.GetTypeCarburantByIdAsync(type);
            if (typeCarburant == null)
                return NotFound(new { message = $"Type de carburant '{type}' non trouvé." });
            
            return Ok(typeCarburant);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la récupération du type {Type}", type);
            return StatusCode(500, new { error = ex.Message });
        }
    }

    // POST: api/achats/types-carburants
    [HttpPost]
    public async Task<ActionResult<TypeCarburantDto>> CreateTypeCarburant(CreateTypeCarburantDto createDto)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(createDto.Type))
                return BadRequest(new { error = "Le type de carburant est requis." });

            var typeCarburant = await _typeCarburantService.CreateTypeCarburantAsync(createDto);
            return CreatedAtAction(nameof(GetTypeCarburantById), new { type = typeCarburant.Type }, typeCarburant);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la création du type {Type}", createDto.Type);
            return StatusCode(500, new { error = ex.Message });
        }
    }

    // PUT: api/achats/types-carburants/{type}
    [HttpPut("{type}")]
    public async Task<ActionResult<TypeCarburantDto>> UpdateTypeCarburant(string type, UpdateTypeCarburantDto updateDto)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(updateDto.Type))
                return BadRequest(new { error = "Le type de carburant est requis." });

            var typeCarburant = await _typeCarburantService.UpdateTypeCarburantAsync(type, updateDto);
            return Ok(typeCarburant);
        }
        catch (InvalidOperationException ex)
        {
            if (ex.Message.Contains("non trouvé"))
                return NotFound(new { error = ex.Message });
            
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la mise à jour du type {Type}", type);
            return StatusCode(500, new { error = ex.Message });
        }
    }

    // DELETE: api/achats/types-carburants/{type}
    [HttpDelete("{type}")]
    public async Task<IActionResult> DeleteTypeCarburant(string type)
    {
        try
        {
            var result = await _typeCarburantService.DeleteTypeCarburantAsync(type);
            if (!result)
                return NotFound(new { message = $"Type de carburant '{type}' non trouvé." });
            
            return NoContent();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la suppression du type {Type}", type);
            return StatusCode(500, new { error = ex.Message });
        }
    }

    // GET: api/achats/types-carburants/check/{type}
    [HttpGet("check/{type}")]
    public async Task<ActionResult<bool>> CheckTypeCarburantExists(string type)
    {
        var exists = await _typeCarburantService.TypeCarburantExistsAsync(type);
        return Ok(new { exists });
    }
}
using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class TypesVehiculesController : ControllerBase
{
    private readonly ITypeVehiculeService _typeVehiculeService;

    public TypesVehiculesController(ITypeVehiculeService typeVehiculeService)
    {
        _typeVehiculeService = typeVehiculeService;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<TypeVehiculeDto>>> GetTypesVehicule()
    {
        var types = await _typeVehiculeService.GetAllTypesVehiculeAsync();
        return Ok(types);
    }

    [HttpGet("{designation}")]
    public async Task<ActionResult<TypeVehiculeDto>> GetTypeVehiculeByDesignation(string designation)
    {
        var type = await _typeVehiculeService.GetTypeVehiculeByDesignationAsync(designation);
        if (type == null)
            return NotFound(new { message = $"Type de véhicule '{designation}' non trouvé." });
        
        return Ok(type);
    }

    [HttpPost]
    public async Task<ActionResult<TypeVehiculeDto>> CreateTypeVehicule(CreateTypeVehiculeDto createDto)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(createDto.Designation))
                return BadRequest(new { error = "La désignation est requise." });

            var type = await _typeVehiculeService.CreateTypeVehiculeAsync(createDto);
            return CreatedAtAction(nameof(GetTypeVehiculeByDesignation), 
                new { designation = type.Designation }, type);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }

    [HttpPut("{designation}")]
    public async Task<ActionResult<TypeVehiculeDto>> UpdateTypeVehicule(string designation, UpdateTypeVehiculeDto updateDto)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(updateDto.Designation))
                return BadRequest(new { error = "La désignation est requise." });

            var type = await _typeVehiculeService.UpdateTypeVehiculeAsync(designation, updateDto);
            return Ok(type);
        }
        catch (InvalidOperationException ex)
        {
            if (ex.Message.Contains("non trouvé"))
                return NotFound(new { error = ex.Message });
            
            return BadRequest(new { error = ex.Message });
        }
    }

    [HttpDelete("{designation}")]
    public async Task<IActionResult> DeleteTypeVehicule(string designation)
    {
        var result = await _typeVehiculeService.DeleteTypeVehiculeAsync(designation);
        if (!result)
            return NotFound(new { message = $"Type de véhicule '{designation}' non trouvé." });
        
        return NoContent();
    }

    [HttpGet("check/{designation}")]
    public async Task<ActionResult<bool>> CheckTypeVehiculeExists(string designation)
    {
        var exists = await _typeVehiculeService.TypeVehiculeExistsAsync(designation);
        return Ok(new { exists });
    }
}
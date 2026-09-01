using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class VehiculesController : ControllerBase
{
    private readonly IVehiculeService _vehiculeService;

    public VehiculesController(IVehiculeService vehiculeService)
    {
        _vehiculeService = vehiculeService;
    }

    // GET: api/vehicules
    [HttpGet]
    public async Task<ActionResult<IEnumerable<VehiculeDto>>> GetVehicules()
    {
        var vehicules = await _vehiculeService.GetAllVehiculesAsync();
        return Ok(vehicules);
    }

    // GET: api/vehicules/{immatriculation}
    [HttpGet("{immatriculation}")]
    public async Task<ActionResult<VehiculeDto>> GetVehiculeByImmatriculation(string immatriculation)
    {
        var vehicule = await _vehiculeService.GetVehiculeByImmatriculationAsync(immatriculation);
        if (vehicule == null)
            return NotFound(new { message = $"Véhicule avec l'immatriculation {immatriculation} non trouvé." });
        
        return Ok(vehicule);
    }

    // POST: api/vehicules
    [HttpPost]
    public async Task<ActionResult<VehiculeDto>> CreateVehicule(CreateVehiculeDto createDto)
    {
        try
        {
            var vehicule = await _vehiculeService.CreateVehiculeAsync(createDto);
            return CreatedAtAction(nameof(GetVehiculeByImmatriculation), 
                new { immatriculation = vehicule.Immatriculation }, vehicule);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }

    // PUT: api/vehicules/{immatriculation}
    [HttpPut("{immatriculation}")]
    public async Task<ActionResult<VehiculeDto>> UpdateVehicule(string immatriculation, UpdateVehiculeDto updateDto)
    {
        try
        {
            var vehicule = await _vehiculeService.UpdateVehiculeAsync(immatriculation, updateDto);
            return Ok(vehicule);
        }
        catch (InvalidOperationException ex)
        {
            if (ex.Message.Contains("non trouvé"))
                return NotFound(new { error = ex.Message });
            
            return BadRequest(new { error = ex.Message });
        }
    }

    // DELETE: api/vehicules/{immatriculation}
    [HttpDelete("{immatriculation}")]
    public async Task<IActionResult> DeleteVehicule(string immatriculation)
    {
        var result = await _vehiculeService.DeleteVehiculeAsync(immatriculation);
        if (!result)
            return NotFound(new { message = $"Véhicule avec l'immatriculation {immatriculation} non trouvé." });
        
        return NoContent();
    }

    // GET: api/vehicules/check/{immatriculation}
    [HttpGet("check/{immatriculation}")]
    public async Task<ActionResult<bool>> CheckVehiculeExists(string immatriculation)
    {
        var exists = await _vehiculeService.VehiculeExistsAsync(immatriculation);
        return Ok(new { exists });
    }
}
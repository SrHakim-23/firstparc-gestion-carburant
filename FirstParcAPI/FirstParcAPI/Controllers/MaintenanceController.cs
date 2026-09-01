using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class MaintenanceController : ControllerBase
{
    private readonly IMaintenanceService _maintenanceService;

    public MaintenanceController(IMaintenanceService maintenanceService)
    {
        _maintenanceService = maintenanceService;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<MaintenanceDto>>> GetAllMaintenances()
    {
        var maintenances = await _maintenanceService.GetAllMaintenancesAsync();
        return Ok(maintenances);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<MaintenanceDto>> GetMaintenanceById(int id)
    {
        var maintenance = await _maintenanceService.GetMaintenanceByIdAsync(id);
        if (maintenance == null) return NotFound();
        return Ok(maintenance);
    }

    [HttpGet("vehicule/{immatriculation}")]
    public async Task<ActionResult<MaintenanceDto>> GetMaintenanceByVehicule(string immatriculation)
    {
        var maintenance = await _maintenanceService.GetMaintenanceByVehiculeAsync(immatriculation);
        if (maintenance == null) return NotFound();
        return Ok(maintenance);
    }

    [HttpPost]
    public async Task<ActionResult<MaintenanceDto>> CreateOrUpdateMaintenance(CreateMaintenanceDto createDto)
    {
        try
        {
            var result = await _maintenanceService.CreateOrUpdateMaintenanceAsync(createDto);
            return Ok(result);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<MaintenanceDto>> UpdateMaintenance(int id, UpdateMaintenanceDto updateDto)
    {
        try
        {
            var result = await _maintenanceService.UpdateMaintenanceAsync(id, updateDto);
            return Ok(result);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteMaintenance(int id)
    {
        var result = await _maintenanceService.DeleteMaintenanceAsync(id);
        if (!result) return NotFound();
        return NoContent();
    }

    [HttpGet("alertes")]
    public async Task<ActionResult<IEnumerable<AlerteDto>>> GetAlertes()
    {
        var alertes = await _maintenanceService.GetAlertesAsync();
        return Ok(alertes);
    }
}
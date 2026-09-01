using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class DashboardController : ControllerBase
{
    private readonly IDashboardService _dashboardService;

    public DashboardController(IDashboardService dashboardService)
    {
        _dashboardService = dashboardService;
    }

    [HttpGet("consommation")]
    public async Task<ActionResult<ConsommationDashboardDto>> GetConsommationDashboard(
        [FromQuery] int? annee,
        [FromQuery] int? mois)
    {
        try
        {
            var dashboard = await _dashboardService.GetConsommationDashboardAsync(annee, mois);
            return Ok(dashboard);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }
}
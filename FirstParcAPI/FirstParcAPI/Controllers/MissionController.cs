using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class MissionController : ControllerBase
{
    private readonly IMissionService _missionService;

    public MissionController(IMissionService missionService)
    {
        _missionService = missionService;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<MissionDto>>> GetMissions()
    {
        var missions = await _missionService.GetAllMissionsAsync();
        return Ok(missions);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<MissionDto>> GetMission(int id)
    {
        var mission = await _missionService.GetMissionByIdAsync(id);
        if (mission == null)
            return NotFound();
        return Ok(mission);
    }

    [HttpPost]
    public async Task<ActionResult<MissionDto>> CreateMission(CreateMissionDto createDto)
    {
        try
        {
            var mission = await _missionService.CreateMissionAsync(createDto);
            return Ok(mission);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPut("{id}/statut")]
    public async Task<IActionResult> UpdateStatut(int id, UpdateMissionStatutDto updateDto)
    {
        var result = await _missionService.UpdateMissionStatutAsync(id, updateDto);
        if (!result)
            return NotFound();
        return Ok();
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteMission(int id)
    {
        var result = await _missionService.DeleteMissionAsync(id);
        if (!result)
            return NotFound();
        return NoContent();
    }
}
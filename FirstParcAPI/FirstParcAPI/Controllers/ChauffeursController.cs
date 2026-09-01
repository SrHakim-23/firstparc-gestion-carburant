using Microsoft.AspNetCore.Mvc;
using FirstParcAPI.DTOs;
using FirstParcAPI.Services;

namespace FirstParcAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class ChauffeursController : ControllerBase
{
    private readonly IChauffeurService _chauffeurService;

    public ChauffeursController(IChauffeurService chauffeurService)
    {
        _chauffeurService = chauffeurService;
    }

    
    [HttpGet]
    public async Task<ActionResult<IEnumerable<ChauffeurDto>>> GetChauffeurs()
    {
        try
        {
            var chauffeurs = await _chauffeurService.GetAllChauffeursAsync();
            return Ok(chauffeurs);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpGet("{matricule}")]
    public async Task<ActionResult<ChauffeurDto>> GetChauffeurByMatricule(string matricule)
    {
        var chauffeur = await _chauffeurService.GetChauffeurByMatriculeAsync(matricule);
        if (chauffeur == null)
            return NotFound(new { message = $"Chauffeur avec le matricule {matricule} non trouvé." });
        
        return Ok(chauffeur);
    }

    [HttpGet("email/{email}")]
    public async Task<ActionResult<ChauffeurDto>> GetChauffeurByEmail(string email)
    {
        var chauffeur = await _chauffeurService.GetChauffeurByEmailAsync(email);
        if (chauffeur == null)
            return NotFound(new { message = $"Chauffeur avec l'email {email} non trouvé." });
        
        return Ok(chauffeur);
    }

    [HttpPost]
    public async Task<ActionResult<ChauffeurDto>> CreateChauffeur(CreateChauffeurDto createDto)
    {
        try
        {
            var chauffeur = await _chauffeurService.CreateChauffeurAsync(createDto);
            return CreatedAtAction(nameof(GetChauffeurByMatricule), 
                new { matricule = chauffeur.Matricule }, chauffeur);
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

    [HttpPut("{matricule}")]
    public async Task<ActionResult<ChauffeurDto>> UpdateChauffeur(string matricule, UpdateChauffeurDto updateDto)
    {
        try
        {
            var chauffeur = await _chauffeurService.UpdateChauffeurAsync(matricule, updateDto);
            return Ok(chauffeur);
        }
        catch (InvalidOperationException ex)
        {
            if (ex.Message.Contains("non trouvé"))
                return NotFound(new { error = ex.Message });
            
            return BadRequest(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpDelete("{matricule}")]
    public async Task<IActionResult> DeleteChauffeur(string matricule)
    {
        try
        {
            var result = await _chauffeurService.DeleteChauffeurAsync(matricule);
            if (!result)
                return NotFound(new { message = $"Chauffeur avec le matricule {matricule} non trouvé." });
            
            return NoContent();
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPatch("{matricule}/password")]
    public async Task<IActionResult> ChangePassword(string matricule, ChangePasswordDto changeDto)
    {
        try
        {
            var result = await _chauffeurService.ChangePasswordAsync(matricule, changeDto.NouveauMotDePasse);
            if (!result)
                return NotFound(new { message = $"Chauffeur avec le matricule {matricule} non trouvé." });
            
            return Ok(new { message = "Mot de passe modifié avec succès" });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPost("forgot-password")]
    public async Task<IActionResult> ForgotPassword([FromBody] ForgotPasswordDto forgotDto)
    {
        try
        {
            var result = await _chauffeurService.ForgotPasswordAsync(forgotDto.Email);
            if (!result)
                return NotFound(new { error = "Email non trouvé" });
        
            return Ok(new { message = "Un nouveau mot de passe a été envoyé à votre adresse email" });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { error = ex.Message });
        }
    }

    [HttpPost("login")]
    public async Task<ActionResult<LoginResponseDto>> Login(LoginChauffeurDto loginDto)
    {
        try
        {
            var result = await _chauffeurService.LoginAsync(loginDto.Email, loginDto.MotDePasse);
            if (result == null)
                return Unauthorized(new { error = "Email ou mot de passe incorrect" });
            
            return Ok(result);
        }
        catch (InvalidOperationException ex)
        {
            return Unauthorized(new { error = ex.Message });
        }
    }

    [HttpGet("check/{matricule}")]
    public async Task<ActionResult<bool>> CheckChauffeurExists(string matricule)
    {
        var exists = await _chauffeurService.ChauffeurExistsAsync(matricule);
        return Ok(new { exists });
    }
}
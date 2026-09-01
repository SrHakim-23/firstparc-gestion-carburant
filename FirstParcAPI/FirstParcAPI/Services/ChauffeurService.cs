using AutoMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using FirstParcAPI.Data;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;
using MailKit.Net.Smtp;
using MimeKit;

namespace FirstParcAPI.Services
{
    public class ChauffeurService : IChauffeurService
    {
        private readonly ApplicationDbContext _context;
        private readonly IMapper _mapper;
        private readonly IConfiguration _configuration;

        public ChauffeurService(ApplicationDbContext context, IMapper mapper, IConfiguration configuration)
        {
            _context = context;
            _mapper = mapper;
            _configuration = configuration;
        }

        private string HashPassword(string password)
        {
            using var sha256 = SHA256.Create();
            var hashedBytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
            return Convert.ToBase64String(hashedBytes);
        }

        private bool VerifyPassword(string password, string hash)
        {
            var hashedPassword = HashPassword(password);
            return hashedPassword == hash;
        }

        private string GenerateJwtToken(Chauffeur chauffeur)
        {
            var jwtKey = _configuration["Jwt:Key"] ?? "SuperSecretKey1234567890!@#$%";
            var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey));
            var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var claims = new[]
            {
                new Claim(ClaimTypes.NameIdentifier, chauffeur.Matricule),
                new Claim(ClaimTypes.Email, chauffeur.Email),
                new Claim(ClaimTypes.GivenName, chauffeur.Prenom),
                new Claim(ClaimTypes.Surname, chauffeur.Nom),
                new Claim(ClaimTypes.Role, "Chauffeur")
            };

            var token = new JwtSecurityToken(
                issuer: _configuration["Jwt:Issuer"] ?? "FirstParcAPI",
                audience: _configuration["Jwt:Audience"] ?? "FirstParcAPIClient",
                claims: claims,
                expires: DateTime.UtcNow.AddDays(1),
                signingCredentials: credentials
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        public async Task<IEnumerable<ChauffeurDto>> GetAllChauffeursAsync()
        {
            var chauffeurs = await _context.Chauffeurs
                .Where(c => !c.IsDeleted)
                .OrderBy(c => c.Matricule)
                .ToListAsync();

            return _mapper.Map<IEnumerable<ChauffeurDto>>(chauffeurs);
        }

        public async Task<ChauffeurDto?> GetChauffeurByMatriculeAsync(string matricule)
        {
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Matricule == matricule && !c.IsDeleted);

            return chauffeur == null ? null : _mapper.Map<ChauffeurDto>(chauffeur);
        }

        public async Task<ChauffeurDto?> GetChauffeurByEmailAsync(string email)
        {
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Email == email && !c.IsDeleted);

            return chauffeur == null ? null : _mapper.Map<ChauffeurDto>(chauffeur);
        }

        public async Task<ChauffeurDto> CreateChauffeurAsync(CreateChauffeurDto createDto)
        {
            // Vérifier si le matricule existe déjà
            var exists = await _context.Chauffeurs
                .AnyAsync(c => c.Matricule == createDto.Matricule);

            if (exists)
                throw new InvalidOperationException($"Le chauffeur avec le matricule {createDto.Matricule} existe déjà.");

            // Vérifier si l'email existe déjà
            var emailExists = await _context.Chauffeurs
                .AnyAsync(c => c.Email == createDto.Email);

            if (emailExists)
                throw new InvalidOperationException($"L'email {createDto.Email} est déjà utilisé.");

            var chauffeur = _mapper.Map<Chauffeur>(createDto);
            chauffeur.PasswordHash = HashPassword(createDto.MotDePasse);
            chauffeur.CreatedAt = DateTime.UtcNow;
            chauffeur.IsDeleted = false;

            _context.Chauffeurs.Add(chauffeur);
            await _context.SaveChangesAsync();

            return _mapper.Map<ChauffeurDto>(chauffeur);
        }

        public async Task<ChauffeurDto> UpdateChauffeurAsync(string matricule, UpdateChauffeurDto updateDto)
        {
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Matricule == matricule && !c.IsDeleted);

            if (chauffeur == null)
                throw new InvalidOperationException($"Chauffeur avec le matricule {matricule} non trouvé.");

            // Vérifier si l'email n'est pas déjà utilisé par un autre chauffeur
            var emailExists = await _context.Chauffeurs
                .AnyAsync(c => c.Email == updateDto.Email && c.Matricule != matricule);

            if (emailExists)
                throw new InvalidOperationException($"L'email {updateDto.Email} est déjà utilisé par un autre chauffeur.");

            _mapper.Map(updateDto, chauffeur);
            chauffeur.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return _mapper.Map<ChauffeurDto>(chauffeur);
        }

        public async Task<bool> DeleteChauffeurAsync(string matricule)
        {
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Matricule == matricule && !c.IsDeleted);

            if (chauffeur == null)
                return false;

            chauffeur.IsDeleted = true;
            chauffeur.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<bool> ChangePasswordAsync(string matricule, string nouveauMotDePasse)
        {
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Matricule == matricule && !c.IsDeleted);

            if (chauffeur == null)
                return false;

            chauffeur.PasswordHash = HashPassword(nouveauMotDePasse);
            chauffeur.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return true;
        }

        public async Task<LoginResponseDto?> LoginAsync(string email, string motDePasse)
        {
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Email == email && !c.IsDeleted);

            if (chauffeur == null)
                return null;

            if (chauffeur.Statut != "Actif")
                throw new InvalidOperationException("Votre compte est désactivé. Veuillez contacter l'administrateur.");

            if (!VerifyPassword(motDePasse, chauffeur.PasswordHash ?? ""))
                return null;

            // GÉNÉRER LE TOKEN JWT
            var token = GenerateJwtToken(chauffeur);

            return new LoginResponseDto
            {
                Token = token,
                Matricule = chauffeur.Matricule,
                Prenom = chauffeur.Prenom,
                Nom = chauffeur.Nom,
                Email = chauffeur.Email,
                Statut = chauffeur.Statut
            };
        }

        public async Task<bool> ChauffeurExistsAsync(string matricule)
        {
            return await _context.Chauffeurs
                .AnyAsync(c => c.Matricule == matricule && !c.IsDeleted);
        }

        public async Task<bool> ForgotPasswordAsync(string email)
        {
            var chauffeur = await _context.Chauffeurs
                .FirstOrDefaultAsync(c => c.Email == email && !c.IsDeleted);
    
            if (chauffeur == null)
                return false;
    
            // Générer un nouveau mot de passe temporaire
            var nouveauMotDePasse = GenerateRandomPassword();
    
            chauffeur.PasswordHash = HashPassword(nouveauMotDePasse); 
            chauffeur.UpdatedAt = DateTime.UtcNow;
    
            await _context.SaveChangesAsync();
    
            // Envoyer l'email (simulé pour l'instant)
            await SendEmailAsync(chauffeur.Email, "Réinitialisation de votre mot de passe", 
                $"Bonjour {chauffeur.Prenom} {chauffeur.Nom},\n\n" +
                $"Votre nouveau mot de passe est : {nouveauMotDePasse}\n\n" +
                $"Cordialement,\nL'équipe FirstParc");
    
            return true;
        }

        private string GenerateRandomPassword()
        {
            const string chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
            var random = new Random();
            return new string(Enumerable.Repeat(chars, 8)
                .Select(s => s[random.Next(s.Length)]).ToArray());
        }

        public async Task SendEmailAsync(string toEmail, string subject, string body)
        {
            // 1. Créer le message
            var email = new MimeMessage();
            email.From.Add(new MailboxAddress("First Parc", "VOTRE_EMAIL@gmail.com"));
            email.To.Add(new MailboxAddress("", toEmail));
            email.Subject = subject;
            email.Body = new TextPart("plain") { Text = body };

            // 2. Configurer et envoyer via le client SMTP
            using var client = new SmtpClient();
    
            // Connexion au serveur SMTP de Gmail
            await client.ConnectAsync("smtp.gmail.com", 587, MailKit.Security.SecureSocketOptions.StartTls);
    
            // Authentification avec votre email et le MOT DE PASSE D'APPLICATION
            await client.AuthenticateAsync("hakimsrihi1@gmail.com", "ilvv kgxx wkye htgg");
    
            // Envoi du message
            await client.SendAsync(email);
    
            // Déconnexion propre
            await client.DisconnectAsync(true);
        }
    }
}
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using System.Security.Cryptography;
using FirstParcAPI.Data;
using FirstParcAPI.Services;
using FirstParcAPI.Mappings;
using FirstParcAPI.Models;

var builder = WebApplication.CreateBuilder(args);

// Ajouter les services
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Connexion à PostgreSQL
builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));

// CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

// Ajouter AutoMapper
builder.Services.AddAutoMapper(typeof(MappingProfile));

// Ajouter les services
builder.Services.AddScoped<IVehiculeService, VehiculeService>();
builder.Services.AddScoped<IChauffeurService, ChauffeurService>();
builder.Services.AddScoped<ICarteCarburantService, CarteCarburantService>();
builder.Services.AddScoped<IAffectationService, AffectationService>();
builder.Services.AddScoped<IMissionService, MissionService>();
builder.Services.AddScoped<IConsommationService, ConsommationService>();
builder.Services.AddScoped<ITypeVehiculeService, TypeVehiculeService>();
builder.Services.AddScoped<ITypeCarburantService, TypeCarburantService>();
builder.Services.AddScoped<IMaintenanceService, MaintenanceService>();
builder.Services.AddScoped<IDashboardService, DashboardService>();
// JWT Configuration
var jwtKey = builder.Configuration["Jwt:Key"];
if (string.IsNullOrEmpty(jwtKey))
    throw new InvalidOperationException("JWT Key not configured");

var key = Encoding.UTF8.GetBytes(jwtKey);
/*
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidAudience = builder.Configuration["Jwt:Audience"],
            IssuerSigningKey = new SymmetricSecurityKey(key)
        };
    });
*/
var app = builder.Build();

// ✅ Pipeline HTTP - DOIT ÊTRE APRÈS builder.Build()
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors("AllowAll");
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

//  ✅ SEED DATA - Créer un compte admin par défaut (si la table Users existe)

/* using (var scope = app.Services.CreateScope())
{
    var context = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    
    // Vérifier si la table Users existe (DbContext doit avoir DbSet<User>)
    // Si vous n'avez pas encore la table Users, commentez ce bloc
    try
    {
        if (!context.Users.Any())
        {
            context.Users.Add(new User
            {
                Email = "admin@firstparc.com",
                PasswordHash = HashPassword("Admin123!"),
                Role = "Admin",
                Nom = "Admin",
                Prenom = "FirstParc",
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            });
            await context.SaveChangesAsync();
            Console.WriteLine("✅ Compte admin créé: admin@firstparc.com / Admin123!");
        }
    }
    catch (Exception ex)
    {
        Console.WriteLine($"⚠️ Table Users non trouvée: {ex.Message}");
        Console.WriteLine("Le compte admin n'a pas été créé automatiquement.");
    }
}



// ✅ Fonction de hashage
static string HashPassword(string password)
{
    using var sha256 = SHA256.Create();
    var hashedBytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
    return Convert.ToBase64String(hashedBytes);
}*/
app.Run();
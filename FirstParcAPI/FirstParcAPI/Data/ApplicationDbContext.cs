using Microsoft.EntityFrameworkCore;
using FirstParcAPI.Models;

namespace FirstParcAPI.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }

        // DbSets pour tous les modèles
        public DbSet<Vehicule> Vehicules { get; set; }
        public DbSet<Chauffeur> Chauffeurs { get; set; }
        public DbSet<CarteCarburant> CartesCarburant { get; set; }
        public DbSet<Affectation> Affectations { get; set; }
        public DbSet<Mission> Missions { get; set; }
        public DbSet<Consommation> Consommations { get; set; }
        public DbSet<TypeVehicule> TypesVehicules { get; set; }
        public DbSet<TypeCarburant> TypesCarburants { get; set; }
        public DbSet<Maintenance> Maintenances { get; set; }
        
        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Configurations 
            modelBuilder.Entity<Vehicule>()
                .HasIndex(v => v.Immatriculation)
                .IsUnique();
            
            modelBuilder.Entity<TypeVehicule>()
                .HasIndex(t => t.Designation)
                .IsUnique();
            
            modelBuilder.Entity<TypeCarburant>()
                .HasIndex(t => t.Type)
                .IsUnique();

            modelBuilder.Entity<Chauffeur>()
                .HasIndex(c => c.Matricule)
                .IsUnique();

            modelBuilder.Entity<Chauffeur>()
                .HasIndex(c => c.Email)
                .IsUnique();
            
            // Index unique sur NumeroCarte
            modelBuilder.Entity<CarteCarburant>()
                .HasIndex(c => c.NumeroCarte)
                .IsUnique();

            // Index sur Operateur pour les recherches
            modelBuilder.Entity<CarteCarburant>()
                .HasIndex(c => c.Operateur);

            // Index sur TypeCarte
            modelBuilder.Entity<CarteCarburant>()
                .HasIndex(c => c.TypeCarte);

            modelBuilder.Entity<Affectation>()
                .HasIndex(a => a.ChauffeurMatricule);
    
            modelBuilder.Entity<Affectation>()
                .HasIndex(a => a.VehiculeImmatriculation);
    
            modelBuilder.Entity<Affectation>()
                .HasIndex(a => a.CarteNumero);
    
            modelBuilder.Entity<Affectation>()
                .HasIndex(a => a.Statut);
            
            modelBuilder.Entity<Mission>()
                .HasIndex(m => m.NumeroMission)
                .IsUnique();
            
            modelBuilder.Entity<Mission>()
                .HasIndex(m => m.ChauffeurMatricule);
            
            modelBuilder.Entity<Mission>()
                .HasIndex(m => m.VehiculeImmatriculation);
            
            modelBuilder.Entity<Mission>()
                .HasIndex(m => m.Statut);
            
            // Correction ici : suppression du point-virgule en trop
            modelBuilder.Entity<Maintenance>()
                .HasIndex(m => m.VehiculeImmatriculation)
                .IsUnique();  // ← Supprimer le point-virgule après cette ligne
        }
    }
}
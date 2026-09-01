using AutoMapper;
using FirstParcAPI.Models;
using FirstParcAPI.DTOs;

namespace FirstParcAPI.Mappings
{
    public class MappingProfile : Profile
    {
        public MappingProfile()
        {
            // Vehicule mappings
            CreateMap<Vehicule, VehiculeDto>();
            CreateMap<CreateVehiculeDto, Vehicule>()
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());

            CreateMap<UpdateVehiculeDto, Vehicule>()
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());
            
            // TypeVehicule mappings
            CreateMap<TypeVehicule, TypeVehiculeDto>();
            CreateMap<CreateTypeVehiculeDto, TypeVehicule>()
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());

            CreateMap<UpdateTypeVehiculeDto, TypeVehicule>()
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());
            // TypeCarburant mappings (comme Vehicule)
            CreateMap<TypeCarburant, TypeCarburantDto>();
            CreateMap<CreateTypeCarburantDto, TypeCarburant>()
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());

            CreateMap<UpdateTypeCarburantDto, TypeCarburant>()  
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());
            // Chauffeur mappings
            CreateMap<Chauffeur, ChauffeurDto>();
            
            CreateMap<CreateChauffeurDto, Chauffeur>()
                .ForMember(dest => dest.PasswordHash, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());

            CreateMap<UpdateChauffeurDto, Chauffeur>()
                .ForMember(dest => dest.Matricule, opt => opt.Ignore())
                .ForMember(dest => dest.PasswordHash, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());
            // CarteCarburant mappings
            CreateMap<CarteCarburant, CarteCarburantDto>();
            CreateMap<CarteCarburant, CarteCarburantDto>()
                .ForMember(dest => dest.NumeroCarte, opt => opt.MapFrom(src => src.NumeroCarte))
                .ForMember(dest => dest.Intitule, opt => opt.MapFrom(src => src.Intitule))
                .ForMember(dest => dest.TypeCarte, opt => opt.MapFrom(src => src.TypeCarte))
                .ForMember(dest => dest.SoldeCarte, opt => opt.MapFrom(src => src.SoldeCarte))
                .ForMember(dest => dest.Operateur, opt => opt.MapFrom(src => src.Operateur))
                .ForMember(dest => dest.Departement, opt => opt.MapFrom(src => src.Departement))
                .ForMember(dest => dest.Direction, opt => opt.MapFrom(src => src.Direction))
                .ForMember(dest => dest.CodeCarte, opt => opt.MapFrom(src => src.CodeCarte))
                .ForMember(dest => dest.DateExpiration, opt => opt.MapFrom(src => src.DateExpiration));

            CreateMap<CreateCarteCarburantDto, CarteCarburant>()
                .ForMember(dest => dest.IsActive, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore());

            CreateMap<UpdateCarteCarburantDto, CarteCarburant>()
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore());
            CreateMap<Affectation, AffectationDto>()
                .ForMember(dest => dest.ChauffeurNom, opt => opt.MapFrom(src => src.Chauffeur != null ? src.Chauffeur.Nom : null))
                .ForMember(dest => dest.ChauffeurPrenom, opt => opt.MapFrom(src => src.Chauffeur != null ? src.Chauffeur.Prenom : null))
                .ForMember(dest => dest.VehiculeLibelle, opt => opt.MapFrom(src => src.Vehicule != null ? $"{src.Vehicule.MarqueVehicule} {src.Vehicule.TypeVehicule}" : null))
                .ForMember(dest => dest.CarteIntitule, opt => opt.MapFrom(src => src.Carte != null ? src.Carte.Intitule : null));

            CreateMap<CreateAffectationDto, Affectation>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore())
                .ForMember(dest => dest.Chauffeur, opt => opt.Ignore())
                .ForMember(dest => dest.Vehicule, opt => opt.Ignore())
                .ForMember(dest => dest.Carte, opt => opt.Ignore());

            CreateMap<UpdateAffectationDto, Affectation>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore());

            CreateMap<TerminerAffectationDto, Affectation>()        
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore());
            // Mission mappings

            CreateMap<Mission, MissionDto>()
                .ForMember(dest => dest.ChauffeurNom, opt => opt.MapFrom(src => src.Chauffeur != null ? src.Chauffeur.Nom : null))
                .ForMember(dest => dest.ChauffeurPrenom, opt => opt.MapFrom(src => src.Chauffeur != null ? src.Chauffeur.Prenom : null))
                .ForMember(dest => dest.VehiculeLibelle, opt => opt.MapFrom(src => src.Vehicule != null ? $"{src.Vehicule.MarqueVehicule} {src.Vehicule.TypeVehicule}" : null));

            CreateMap<CreateMissionDto, Mission>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.NumeroMission, opt => opt.Ignore())
                .ForMember(dest => dest.Statut, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());        
            // Consommation mappings
            CreateMap<Consommation, ConsommationDto>()
                .ForMember(dest => dest.ChauffeurNom, opt => opt.MapFrom(src => src.Chauffeur != null ? src.Chauffeur.Nom : null))
                .ForMember(dest => dest.ChauffeurPrenom, opt => opt.MapFrom(src => src.Chauffeur != null ? src.Chauffeur.Prenom : null))
                .ForMember(dest => dest.VehiculeLibelle, opt => opt.MapFrom(src => src.Vehicule != null ? $"{src.Vehicule.MarqueVehicule} {src.Vehicule.TypeVehicule}" : null));

            CreateMap<CreateConsommationDto, Consommation>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());

            CreateMap<UpdateConsommationDto, Consommation>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore());
            // Maintenance mappings
            CreateMap<Maintenance, MaintenanceDto>()
                .ForMember(dest => dest.VehiculeLibelle, opt => opt.MapFrom(src => src.Vehicule != null ? $"{src.Vehicule.MarqueVehicule} {src.Vehicule.TypeVehicule}" : null));
            CreateMap<CreateMaintenanceDto, Maintenance>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore())
                .ForMember(dest => dest.Vehicule, opt => opt.Ignore());
            CreateMap<UpdateMaintenanceDto, Maintenance>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.UpdatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.IsDeleted, opt => opt.Ignore());
        }
        
    }
}
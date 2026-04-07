namespace SahanaKutuphane.Models
{
    using System.Configuration;
    using Microsoft.EntityFrameworkCore;

    public class KutuphaneDB : DbContext
    {
        public DbSet<Admin> Admin { get; set; }
        public DbSet<Kitap> Kitap { get; set; }
        public DbSet<Uye> Uye { get; set; }

        protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
        {
            if (!optionsBuilder.IsConfigured)
            {
                var cs = ConfigurationManager.ConnectionStrings["KutuphaneDB"]?.ConnectionString;
                optionsBuilder.UseSqlite(cs ?? "Data Source=Kutuphane.db");
            }
        }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<Kitap>()
                .HasMany(k => k.Uye)
                .WithOne(u => u.Kitap)
                .HasForeignKey(u => u.KitapId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<Uye>()
                .HasMany(u => u.Admin)
                .WithOne(a => a.Uye)
                .HasForeignKey(a => a.UyeId)
                .OnDelete(DeleteBehavior.Restrict);
        }
    }
}

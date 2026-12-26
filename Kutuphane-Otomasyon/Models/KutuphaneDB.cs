namespace SahanaKutuphane.Models
{
    using Microsoft.EntityFrameworkCore;

    public class KutuphaneDB : DbContext
    {
        public KutuphaneDB(DbContextOptions<KutuphaneDB> options)
            : base(options)
        {
        }

        public DbSet<Admin> Admin { get; set; }
        public DbSet<Kitap> Kitap { get; set; }
        public DbSet<Uye> Uye { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            // Bir üye birden çok kitap alabilir; kitap boştaysa UyeId null'dır.
            modelBuilder.Entity<Uye>()
                .HasMany(u => u.Kitap)
                .WithOne(k => k.Uye)
                .HasForeignKey(k => k.UyeId)
                .OnDelete(DeleteBehavior.SetNull);

            modelBuilder.Entity<Uye>()
                .HasMany(u => u.Admin)
                .WithOne(a => a.Uye)
                .HasForeignKey(a => a.UyeId)
                .OnDelete(DeleteBehavior.Restrict);
        }
    }
}

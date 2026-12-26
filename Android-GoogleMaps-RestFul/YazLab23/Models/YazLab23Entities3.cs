namespace YazLab23.Models
{
    using Microsoft.EntityFrameworkCore;

    public partial class YazLab23Entities3 : DbContext
    {
        public YazLab23Entities3(DbContextOptions<YazLab23Entities3> options)
            : base(options)
        {
        }

        public virtual DbSet<Kampanya> Kampanya { get; set; }
        public virtual DbSet<Kullanici> Kullanici { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            // Kullanıcı adı eskiden birincil anahtardı; SQLite otomatik sayıyı yalnızca anahtarda verdiği için
            // anahtar KullaniciID oldu, ad ise büyük/küçük harf duyarsız benzersiz alan olarak kaldı.
            modelBuilder.Entity<Kullanici>().Property(k => k.KullaniciAdi).UseCollation("NOCASE");
            modelBuilder.Entity<Kullanici>().HasIndex(k => k.KullaniciAdi).IsUnique();
        }

        /// <summary>Database\Schema.sql'deki tabloları ve örnek kayıtları ilk açılışta oluşturur.</summary>
        public void OlusturVeDoldur()
        {
            if (!Database.EnsureCreated())
            {
                return;
            }

            Kullanici.Add(new Kullanici { KullaniciAdi = "demo", Kullanicisifre = Sifreleme.Ozetle("demo123") });
            Kampanya.Add(new Kampanya
            {
                FirmaAdi = "Ornek Firma", FirmaLokasyonX = 41, FirmaLokasyonY = 29, KampanyaIcerik = "Yaz kampanyasi",
                KampanyaSuresi = 30, KampanyaTarih = "2026-01-01", Tur = "Giyim"
            });
            Kampanya.Add(new Kampanya
            {
                FirmaAdi = "Ikinci Firma", FirmaLokasyonX = 39, FirmaLokasyonY = 35, KampanyaIcerik = "Kis indirimi",
                KampanyaSuresi = 14, KampanyaTarih = "2026-02-01", Tur = "Elektronik"
            });
            SaveChanges();
        }
    }
}

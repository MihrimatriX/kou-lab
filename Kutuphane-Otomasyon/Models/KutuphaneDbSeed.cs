namespace SahanaKutuphane.Models
{
    using System;
    using System.Linq;
    using Microsoft.Extensions.Configuration;

    public static class KutuphaneDbSeed
    {
        public static void EnsureCreatedAndSeed(KutuphaneDB db, IConfiguration ayarlar)
        {
            // Tablolar ilk kez oluşturulduysa örnek kayıtlar eklenir.
            if (!db.Database.EnsureCreated())
            {
                return;
            }

            db.Kitap.Add(new Kitap
            {
                KitapAd = "Örnek Kitap",
                KitapISBN = "9780000000000",
                KitapResimURL = "~/Content/AdminLayout/img/ornek-kitap.png",
                KitapAciklama = "Yerel SQLite veritabanı örnek kaydı",
                AlmaTarih = null,
                GetirmeTarih = DateTime.Today,
                Kullanımda = 0
            });

            var hesap = ayarlar.GetSection("IlkHesaplar");
            var uye = new Uye
            {
                UyeAd = hesap["UyeAd"] ?? "uye",
                UyeSifre = Sifreleme.Ozetle(hesap["UyeSifre"] ?? "123")
            };
            db.Admin.Add(new Admin
            {
                AdminAd = hesap["AdminAd"] ?? "admin",
                AdminSifre = Sifreleme.Ozetle(hesap["AdminSifre"] ?? "123"),
                Uye = uye
            });
            db.SaveChanges();
        }
    }
}

namespace SahanaKutuphane.Models
{
    using System;
    using System.Linq;
    using Microsoft.EntityFrameworkCore;

    public static class KutuphaneDbSeed
    {
        public static void EnsureCreatedAndSeed(KutuphaneDB db)
        {
            db.Database.EnsureCreated();

            if (db.Kitap.Any())
            {
                return;
            }

            var kitap = new Kitap
            {
                KitapAd = "Örnek Kitap",
                KitapISBN = "9780000000000",
                KitapResimURL = "~/Uploads/Kitaplar/placeholder.txt",
                KitapAciklama = "Yerel SQLite veritabanı örnek kaydı",
                AlmaTarih = null,
                GetirmeTarih = DateTime.UtcNow.Date,
                Kullanımda = 0
            };
            db.Kitap.Add(kitap);
            db.SaveChanges();

            var uye = new Uye
            {
                UyeAd = "uye",
                UyeSifre = "123",
                CezaliKitap = null,
                UyeFoto = null,
                KitapId = kitap.KitapId
            };
            db.Uye.Add(uye);
            db.SaveChanges();

            db.Admin.Add(new Admin
            {
                AdminAd = "admin",
                AdminSifre = "123",
                UyeId = uye.UyeId
            });
            db.SaveChanges();
        }
    }
}

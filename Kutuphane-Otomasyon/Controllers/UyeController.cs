using SahanaKutuphane.Models;
using System;
using System.Globalization;
using System.Linq;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace SahanaKutuphane.Controllers
{
    [Authorize(Roles = "Uye")]
    public class UyeController : Controller
    {
        private readonly KutuphaneDB database;

        public UyeController(KutuphaneDB database)
        {
            this.database = database;
        }

        private int UyeId
        {
            get { return int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier), CultureInfo.InvariantCulture); }
        }

        public ActionResult Index()
        {
            int uyeId = UyeId;
            var ustum = database.Kitap.Where(x => x.UyeId == uyeId).ToList();

            ViewBag.UstumdekiSayisi = ustum.Count;
            ViewBag.GecenSayisi = ustum.Count(x => x.GetirmeTarih < DateTime.Today);
            ViewBag.CezaliSayisi = database.Uye.Count(x => x.UyeId == uyeId && x.CezaliKitap != null && x.CezaliKitap != "");
            return View(ustum);
        }

        public ActionResult KitapAl()
        {
            return View();
        }

        [HttpPost]
        public ActionResult KitapAl(int id)
        {
            var kitap = database.Kitap.Find(id);
            if (kitap == null)
            {
                return NotFound("Kitap bulunamadı.");
            }

            if (kitap.UyeId != null)
            {
                TempData["Mesaj"] = "\"" + kitap.KitapAd + "\" şu anda bir üyede, alınamaz.";
            }
            else
            {
                kitap.AlmaTarih = DateTime.Now;
                kitap.GetirmeTarih = null;
                kitap.Kullanımda = 1;
                kitap.UyeId = UyeId;
                database.SaveChanges();
                TempData["Mesaj"] = "\"" + kitap.KitapAd + "\" üzerinize alındı.";
            }
            return Redirect("/Uye/KitapAl");
        }

        public ActionResult KitapAra()
        {
            return View(database.Kitap.ToList());
        }

        public ActionResult KitapVer()
        {
            return View();
        }

        [HttpPost]
        public ActionResult KitapVer(int id)
        {
            var kitap = database.Kitap.Find(id);
            // Üye yalnızca kendi üzerindeki kitabı geri verebilir.
            if (kitap == null || kitap.UyeId != UyeId)
            {
                return NotFound("Bu kitap üzerinizde değil.");
            }

            kitap.GetirmeTarih = DateTime.Now;
            kitap.Kullanımda = 0;
            kitap.UyeId = null;
            database.SaveChanges();
            TempData["Mesaj"] = "\"" + kitap.KitapAd + "\" geri verildi.";
            return Redirect("/Uye/KitapVer");
        }
    }
}

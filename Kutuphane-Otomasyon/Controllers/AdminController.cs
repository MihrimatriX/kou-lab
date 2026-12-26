using SahanaKutuphane.Models;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;

namespace SahanaKutuphane.Controllers
{
    [Authorize(Roles = "Admin")]
    public class AdminController : Controller
    {
        // Olmayan kullanıcıda da aynı hesap yapılsın diye; yanıt süresi kullanıcı adını ele vermez.
        private static readonly string BosOzet = Sifreleme.Ozetle(Guid.NewGuid().ToString());

        private readonly KutuphaneDB database;
        private readonly string kok;

        public AdminController(KutuphaneDB database, IWebHostEnvironment ortam)
        {
            this.database = database;
            kok = ortam.ContentRootPath;
        }

        public ActionResult Index()
        {
            ViewBag.KitapSayisi = database.Kitap.Count();
            ViewBag.UyeSayisi = database.Uye.Count();
            ViewBag.CezaliSayisi = database.Uye.Count(x => x.CezaliKitap != null && x.CezaliKitap != "");
            return View(database.Kitap.ToList());
        }

        public ActionResult Create()
        {
            return View();
        }

        [HttpPost]
        [RequestSizeLimit(6 * 1024 * 1024)]
        public ActionResult Create([Bind("KitapAd,KitapISBN,KitapAciklama")] Kitap kitap, IFormFile KitapResimURL)
        {
            string resim = ResimAl(KitapResimURL, true);
            if (ModelState.IsValid)
            {
                kitap.Kullanımda = 0;
                kitap.GetirmeTarih = DateTime.Now;
                kitap.KitapResimURL = resim;

                database.Kitap.Add(kitap);
                database.SaveChanges();
                return RedirectToAction("Index");
            }
            ResimYukleyici.Sil(resim, kok);
            return View(kitap);
        }

        public ActionResult Edit(int? id)
        {
            var kitap = database.Kitap.Find(id ?? 0);
            if (kitap == null)
            {
                return NotFound("Güncellenecek kitap bulunamadı.");
            }
            return View(kitap);
        }

        [HttpPost]
        [RequestSizeLimit(6 * 1024 * 1024)]
        public ActionResult Edit(int? id, [Bind("KitapAd,KitapISBN,KitapAciklama")] Kitap kitap, IFormFile KitapResimURL)
        {
            var k = database.Kitap.Find(id ?? 0);
            if (k == null)
            {
                return NotFound("Güncellenecek kitap bulunamadı.");
            }

            string resim = ResimAl(KitapResimURL, false);
            if (ModelState.IsValid)
            {
                if (resim != null)
                {
                    ResimYukleyici.Sil(k.KitapResimURL, kok);
                    k.KitapResimURL = resim;
                }

                k.KitapAd = kitap.KitapAd;
                k.KitapISBN = kitap.KitapISBN;
                k.KitapAciklama = kitap.KitapAciklama;

                database.SaveChanges();
                return RedirectToAction("Index");
            }
            ResimYukleyici.Sil(resim, kok);
            kitap.KitapId = k.KitapId;
            kitap.KitapResimURL = k.KitapResimURL;
            return View(kitap);
        }

        // Silme, bağlantıya tıklanarak (GET) değil yalnızca belirteçli POST ile yapılır.
        [HttpPost]
        public ActionResult Delete(int? id)
        {
            var k = database.Kitap.Find(id ?? 0);
            if (k == null)
            {
                return NotFound("Silinecek kitap bulunamadı.");
            }
            if (k.UyeId != null)
            {
                TempData["Mesaj"] = "\"" + k.KitapAd + "\" bir üyede; geri verilmeden silinemez.";
                return RedirectToAction("Index");
            }

            database.Kitap.Remove(k);
            database.SaveChanges();
            ResimYukleyici.Sil(k.KitapResimURL, kok);

            return RedirectToAction("Index");
        }

        public ActionResult UyeGetir()
        {
            var uyeler = database.Uye.Include(x => x.Kitap).ToList();
            return View(uyeler);
        }

        public ActionResult ZamanAtla()
        {
            return View();
        }

        [HttpPost]
        public ActionResult ZamanAtla(string GetirmeTarih)
        {
            if (!DateTime.TryParseExact(GetirmeTarih, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime date))
            {
                ViewBag.Uyari = "Geçerli bir tarih girin.";
                return View();
            }
            var kitapListe = database.Kitap.ToList();

            foreach (var item in kitapListe)
            {
                item.GetirmeTarih = date;
            }
            database.SaveChanges();
            return RedirectToAction("Index");
        }

        [AllowAnonymous]
        public ActionResult LogIn()
        {
            return View();
        }

        // Aynı alan yönetici adını, üye adını veya üye numarasını kabul eder.
        [HttpPost]
        [AllowAnonymous]
        [EnableRateLimiting("giris")]
        public async Task<ActionResult> LogIn(string AdminAd, string AdminSifre)
        {
            var admin = database.Admin.FirstOrDefault(x => x.AdminAd == AdminAd);
            Uye uye = null;
            if (admin == null)
            {
                uye = database.Uye.FirstOrDefault(x => x.UyeAd == AdminAd);
                if (uye == null && int.TryParse(AdminAd, out int uyeId))
                {
                    uye = database.Uye.Find(uyeId);
                }
            }

            string ozet = admin?.AdminSifre ?? uye?.UyeSifre;
            if (Sifreleme.Dogrula(AdminSifre, ozet ?? BosOzet) && ozet != null)
            {
                bool yonetici = admin != null;
                var kimlik = new ClaimsIdentity(new List<Claim>
                {
                    new Claim(ClaimTypes.NameIdentifier, (yonetici ? admin.UyeId : uye.UyeId).ToString(CultureInfo.InvariantCulture)),
                    new Claim(ClaimTypes.Name, yonetici ? admin.AdminAd : uye.UyeAd),
                    new Claim(ClaimTypes.Role, yonetici ? "Admin" : "Uye")
                }, CookieAuthenticationDefaults.AuthenticationScheme);
                await HttpContext.SignInAsync(new ClaimsPrincipal(kimlik));
                return RedirectToAction("Index", yonetici ? "Admin" : "Uye");
            }

            ViewBag.Uyari = "Kullanıcı Adı veya Şifre Yanlıştır.";
            return View();
        }

        [AllowAnonymous]
        public async Task<ActionResult> Logout()
        {
            await HttpContext.SignOutAsync();
            return RedirectToAction("LogIn", "Admin");
        }

        // Resmi kaydedip adresini döndürür; sorun varsa ModelState'e yazar.
        private string ResimAl(IFormFile dosya, bool zorunlu)
        {
            ModelState.Remove("KitapResimURL");
            if (dosya == null)
            {
                if (zorunlu)
                {
                    ModelState.AddModelError("KitapResimURL", "Kitap resmi seçin.");
                }
                return null;
            }
            try
            {
                return ResimYukleyici.Kaydet(dosya, kok);
            }
            catch (InvalidDataException ex)
            {
                ModelState.AddModelError("KitapResimURL", ex.Message);
                return null;
            }
        }
    }
}

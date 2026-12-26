using System.Linq;
using Microsoft.AspNetCore.Mvc;
using YazLab23.Models;

namespace YazLab23.Controllers
{
    [YalnizYerel]
    public class KullaniciGController : Controller
    {
        private readonly YazLab23Entities3 db;

        public KullaniciGController(YazLab23Entities3 db)
        {
            this.db = db;
        }

        // GET: KullaniciG
        public ActionResult Index()
        {
            return View(db.Kullanici.ToList());
        }

        // GET: KullaniciG/Details/demo
        public ActionResult Details(string id)
        {
            return KullaniciGoster(id);
        }

        // GET: KullaniciG/Create
        public ActionResult Create()
        {
            return View();
        }

        // POST: KullaniciG/Create
        // Aşırı gönderim saldırılarından korunmak için yalnızca aşağıdaki özellikler bağlanır.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind("KullaniciAdi,Kullanicisifre")] Kullanici kullanici)
        {
            if (string.IsNullOrEmpty(kullanici.Kullanicisifre))
            {
                ModelState.AddModelError("Kullanicisifre", "Şifre boş olamaz.");
            }
            if (Bul(kullanici.KullaniciAdi) != null)
            {
                ModelState.AddModelError("KullaniciAdi", "Bu kullanıcı adı alınmış.");
            }
            if (ModelState.IsValid)
            {
                kullanici.Kullanicisifre = Sifreleme.Ozetle(kullanici.Kullanicisifre);
                db.Kullanici.Add(kullanici);
                db.SaveChanges();
                return RedirectToAction("Index");
            }

            return View(kullanici);
        }

        // GET: KullaniciG/Edit/demo
        public ActionResult Edit(string id)
        {
            return KullaniciGoster(id);
        }

        // POST: KullaniciG/Edit/demo  (yeni şifre verir)
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind("KullaniciAdi,Kullanicisifre")] Kullanici kullanici)
        {
            Kullanici kayit = Bul(kullanici.KullaniciAdi);
            if (kayit == null)
            {
                return NotFound();
            }
            if (string.IsNullOrEmpty(kullanici.Kullanicisifre))
            {
                ModelState.AddModelError("Kullanicisifre", "Yeni şifreyi girin.");
            }
            if (ModelState.IsValid)
            {
                kayit.Kullanicisifre = Sifreleme.Ozetle(kullanici.Kullanicisifre);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            return View(kayit);
        }

        // GET: KullaniciG/Delete/demo
        public ActionResult Delete(string id)
        {
            return KullaniciGoster(id);
        }

        // POST: KullaniciG/Delete/demo
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            Kullanici kullanici = Bul(id);
            if (kullanici == null)
            {
                return NotFound();
            }
            db.Kullanici.Remove(kullanici);
            db.SaveChanges();
            return RedirectToAction("Index");
        }

        private ActionResult KullaniciGoster(string id)
        {
            if (id == null)
            {
                return BadRequest();
            }
            Kullanici kullanici = Bul(id);
            if (kullanici == null)
            {
                return NotFound();
            }
            return View(kullanici);
        }

        private Kullanici Bul(string ad)
        {
            return db.Kullanici.FirstOrDefault(e => e.KullaniciAdi == ad);
        }
    }
}

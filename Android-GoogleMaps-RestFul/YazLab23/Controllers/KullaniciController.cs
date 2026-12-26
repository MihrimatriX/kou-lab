using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using YazLab23.Models;

namespace YazLab23.Controllers
{
    [ApiController]
    [Route("api/Kullanici")]
    public class KullaniciController : ControllerBase
    {
        // Olmayan kullanıcıda da aynı hesap yapılsın diye; yanıt süresi kullanıcı adını ele vermez.
        private static readonly string BosOzet = Sifreleme.Ozetle(Guid.NewGuid().ToString());

        private readonly YazLab23Entities3 db;

        public KullaniciController(YazLab23Entities3 db)
        {
            this.db = db;
        }

        // GET: api/Kullanici  (şifre alanı dönmez)
        [HttpGet]
        public IEnumerable<Kullanici> GetKullanici()
        {
            return db.Kullanici.AsNoTracking().ToList();
        }

        // GET: api/Kullanici/demo
        [HttpGet("{id}")]
        public ActionResult<Kullanici> GetKullanici(string id)
        {
            Kullanici kullanici = Bul(id);
            if (kullanici == null)
            {
                return NotFound();
            }

            return kullanici;
        }

        // POST: api/Kullanici/giris  -> 200 (KullaniciID, KullaniciAdi) veya 401
        [HttpPost("giris")]
        [EnableRateLimiting("giris")]
        public ActionResult<Kullanici> Giris(KullaniciIstek istek)
        {
            Kullanici kullanici = Bul(istek.KullaniciAdi);
            if (!Sifreleme.Dogrula(istek.Kullanicisifre, kullanici?.Kullanicisifre ?? BosOzet) || kullanici == null)
            {
                return Unauthorized();
            }

            return kullanici;
        }

        // PUT: api/Kullanici/demo
        [YalnizYerel]
        [HttpPut("{id}")]
        public IActionResult PutKullanici(string id, KullaniciIstek istek)
        {
            if (id != istek.KullaniciAdi)
            {
                return BadRequest();
            }

            Kullanici kullanici = Bul(id);
            if (kullanici == null)
            {
                return NotFound();
            }

            kullanici.Kullanicisifre = Sifreleme.Ozetle(istek.Kullanicisifre);
            db.SaveChanges();
            return NoContent();
        }

        // POST: api/Kullanici  -> 201, ad alınmışsa 409
        [HttpPost]
        [EnableRateLimiting("giris")]
        public ActionResult<Kullanici> PostKullanici(KullaniciIstek istek)
        {
            if (Bul(istek.KullaniciAdi) != null)
            {
                return Conflict();
            }

            var kullanici = new Kullanici
            {
                KullaniciAdi = istek.KullaniciAdi,
                Kullanicisifre = Sifreleme.Ozetle(istek.Kullanicisifre)
            };
            db.Kullanici.Add(kullanici);

            try
            {
                db.SaveChanges();
            }
            catch (DbUpdateException)
            {
                // Aynı ad aynı anda iki kez kaydedildiyse benzersiz indeks ikinciyi reddeder.
                db.Entry(kullanici).State = EntityState.Detached;
                if (Bul(istek.KullaniciAdi) != null)
                {
                    return Conflict();
                }
                throw;
            }

            return CreatedAtAction(nameof(GetKullanici), new { id = kullanici.KullaniciAdi }, kullanici);
        }

        // DELETE: api/Kullanici/demo
        [YalnizYerel]
        [HttpDelete("{id}")]
        public ActionResult<Kullanici> DeleteKullanici(string id)
        {
            Kullanici kullanici = Bul(id);
            if (kullanici == null)
            {
                return NotFound();
            }

            db.Kullanici.Remove(kullanici);
            db.SaveChanges();

            return kullanici;
        }

        private Kullanici Bul(string ad)
        {
            return db.Kullanici.FirstOrDefault(e => e.KullaniciAdi == ad);
        }
    }
}

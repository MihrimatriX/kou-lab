using System.Linq;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using YazLab23.Models;

namespace YazLab23.Controllers
{
    [YalnizYerel]
    public class KampanyaGController : Controller
    {
        private readonly YazLab23Entities3 db;

        public KampanyaGController(YazLab23Entities3 db)
        {
            this.db = db;
        }

        // GET: KampanyaG
        public ActionResult Index()
        {
            return View(db.Kampanya.ToList());
        }

        // GET: KampanyaG/Details/5
        public ActionResult Details(int? id)
        {
            return KampanyaGoster(id);
        }

        // GET: KampanyaG/Create
        public ActionResult Create()
        {
            return View();
        }

        // POST: KampanyaG/Create
        // Aşırı gönderim saldırılarından korunmak için yalnızca aşağıdaki özellikler bağlanır.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind("FirmaAdi,FirmaLokasyonX,FirmaLokasyonY,KampanyaIcerik,KampanyaSuresi,KampanyaTarih,Tur")] Kampanya kampanya)
        {
            if (ModelState.IsValid)
            {
                db.Kampanya.Add(kampanya);
                db.SaveChanges();
                return RedirectToAction("Index");
            }

            return View(kampanya);
        }

        // GET: KampanyaG/Edit/5
        public ActionResult Edit(int? id)
        {
            return KampanyaGoster(id);
        }

        // POST: KampanyaG/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind("FirmaID,FirmaAdi,FirmaLokasyonX,FirmaLokasyonY,KampanyaIcerik,KampanyaSuresi,KampanyaTarih,Tur")] Kampanya kampanya)
        {
            if (ModelState.IsValid)
            {
                if (!db.Kampanya.Any(e => e.FirmaID == kampanya.FirmaID))
                {
                    return NotFound();
                }
                db.Entry(kampanya).State = EntityState.Modified;
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            return View(kampanya);
        }

        // GET: KampanyaG/Delete/5
        public ActionResult Delete(int? id)
        {
            return KampanyaGoster(id);
        }

        // POST: KampanyaG/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            Kampanya kampanya = db.Kampanya.Find(id);
            if (kampanya == null)
            {
                return NotFound();
            }
            db.Kampanya.Remove(kampanya);
            db.SaveChanges();
            return RedirectToAction("Index");
        }

        private ActionResult KampanyaGoster(int? id)
        {
            if (id == null)
            {
                return BadRequest();
            }
            Kampanya kampanya = db.Kampanya.Find(id);
            if (kampanya == null)
            {
                return NotFound();
            }
            return View(kampanya);
        }
    }
}

using System.Collections.Generic;
using System.Linq;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using YazLab23.Models;

namespace YazLab23.Controllers
{
    [ApiController]
    [Route("api/Kampanya")]
    public class KampanyaController : ControllerBase
    {
        private readonly YazLab23Entities3 db;

        public KampanyaController(YazLab23Entities3 db)
        {
            this.db = db;
        }

        // GET: api/Kampanya
        [HttpGet]
        public IEnumerable<Kampanya> GetKampanya()
        {
            return db.Kampanya.AsNoTracking().ToList();
        }

        // GET: api/Kampanya/5
        [HttpGet("{id:int}")]
        public ActionResult<Kampanya> GetKampanya(int id)
        {
            Kampanya kampanya = db.Kampanya.Find(id);
            if (kampanya == null)
            {
                return NotFound();
            }

            return kampanya;
        }

        // PUT: api/Kampanya/5
        [YalnizYerel]
        [HttpPut("{id:int}")]
        public IActionResult PutKampanya(int id, Kampanya kampanya)
        {
            if (id != kampanya.FirmaID)
            {
                return BadRequest();
            }
            if (!db.Kampanya.Any(e => e.FirmaID == id))
            {
                return NotFound();
            }

            db.Entry(kampanya).State = EntityState.Modified;
            db.SaveChanges();

            return NoContent();
        }

        // POST: api/Kampanya
        [YalnizYerel]
        [HttpPost]
        public ActionResult<Kampanya> PostKampanya(Kampanya kampanya)
        {
            kampanya.FirmaID = 0; // numarayı veritabanı verir
            db.Kampanya.Add(kampanya);
            db.SaveChanges();

            return CreatedAtAction(nameof(GetKampanya), new { id = kampanya.FirmaID }, kampanya);
        }

        // DELETE: api/Kampanya/5
        [YalnizYerel]
        [HttpDelete("{id:int}")]
        public ActionResult<Kampanya> DeleteKampanya(int id)
        {
            Kampanya kampanya = db.Kampanya.Find(id);
            if (kampanya == null)
            {
                return NotFound();
            }

            db.Kampanya.Remove(kampanya);
            db.SaveChanges();

            return kampanya;
        }
    }
}

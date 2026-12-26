using Microsoft.AspNetCore.Mvc;

namespace YazLab23.Controllers
{
    // GET: Help - API uç noktalarının özeti
    public class HelpController : Controller
    {
        public ActionResult Index()
        {
            return View();
        }
    }
}

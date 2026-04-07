using System.Web.Mvc;
using System.Web.Routing;
using SahanaKutuphane.Models;
using SQLitePCL;

namespace SahanaKutuphane
{
    public class MvcApplication : System.Web.HttpApplication
    {
        protected void Application_Start()
        {
            Batteries_V2.Init();

            AreaRegistration.RegisterAllAreas();
            RouteConfig.RegisterRoutes(RouteTable.Routes);

            using (var db = new KutuphaneDB())
            {
                KutuphaneDbSeed.EnsureCreatedAndSeed(db);
            }
        }
    }
}

using System.Text;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

namespace MuggleAnalyzerEngine
{
    public static class Program
    {
        public static int Main(string[] args)
        {
            // windows-1254 / iso-8859-9 kodlu Türkçe siteler için
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
            return Sunucu.Calistir("Muggle Analyzer Engine", 5051, args, Hizmetler, Hat);
        }

        private static void Hizmetler(WebApplicationBuilder builder)
        {
            builder.Services.AddControllersWithViews(o => o.Filters.Add(new AutoValidateAntiforgeryTokenAttribute()));
        }

        private static void Hat(WebApplication app)
        {
            app.UseStaticFiles();
            app.UseRouting();
            app.MapControllerRoute("Default", "{controller=Home}/{action=Index}/{id?}");
        }
    }
}

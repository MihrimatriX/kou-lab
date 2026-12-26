using System;
using System.IO;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.StaticFiles;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.FileProviders;
using SahanaKutuphane.Models;

namespace SahanaKutuphane
{
    public static class Program
    {
        public static int Main(string[] args)
        {
            return Sunucu.Calistir("Şahane Kütüphane", 5052, args, Hizmetler, Hat);
        }

        private static void Hizmetler(WebApplicationBuilder builder)
        {
            string veri = Path.Combine(builder.Environment.ContentRootPath, "App_Data");
            Directory.CreateDirectory(veri);
            builder.Services.AddDbContext<KutuphaneDB>(o => o.UseSqlite($"Data Source={Path.Combine(veri, "Kutuphane.db")}"));

            // Tüm POST isteklerinde antiforgery belirteci zorunludur.
            builder.Services.AddControllersWithViews(o => o.Filters.Add(new AutoValidateAntiforgeryTokenAttribute()));

            builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme).AddCookie(o =>
            {
                o.Cookie.Name = "SahaneKutuphane";
                o.Cookie.SameSite = SameSiteMode.Strict;
                o.LoginPath = "/Admin/LogIn";
                o.AccessDeniedPath = "/Admin/LogIn";
                o.ExpireTimeSpan = TimeSpan.FromHours(1);
                o.SlidingExpiration = true;
            });
            builder.Services.AddAuthorization();

            // Şifre denemelerini yavaşlatır: aynı adresten dakikada en çok 10 giriş.
            builder.Services.AddRateLimiter(o =>
            {
                o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
                o.OnRejected = async (context, iptal) =>
                {
                    context.HttpContext.Response.ContentType = "text/plain; charset=utf-8";
                    await context.HttpContext.Response.WriteAsync("Çok fazla giriş denemesi. Bir dakika sonra tekrar deneyin.", iptal);
                };
                o.AddPolicy("giris", context => RateLimitPartition.GetFixedWindowLimiter(
                    context.Connection.RemoteIpAddress?.ToString() ?? "",
                    _ => new FixedWindowRateLimiterOptions { PermitLimit = 10, Window = TimeSpan.FromMinutes(1) }));
            });
        }

        private static void Hat(WebApplication app)
        {
            using (var scope = app.Services.CreateScope())
            {
                KutuphaneDbSeed.EnsureCreatedAndSeed(scope.ServiceProvider.GetRequiredService<KutuphaneDB>(), app.Configuration);
            }

            app.UseStaticFiles();

            // Yüklenen kitap resimleri: yalnızca resim uzantıları sunulur.
            string yuklenen = Path.Combine(app.Environment.ContentRootPath, "Uploads");
            Directory.CreateDirectory(yuklenen);
            var turler = new FileExtensionContentTypeProvider();
            turler.Mappings.Clear();
            turler.Mappings[".jpg"] = "image/jpeg";
            turler.Mappings[".png"] = "image/png";
            app.UseStaticFiles(new StaticFileOptions
            {
                FileProvider = new PhysicalFileProvider(yuklenen),
                RequestPath = "/Uploads",
                ContentTypeProvider = turler
            });

            app.UseRouting();
            app.UseRateLimiter();
            app.UseAuthentication();
            app.UseAuthorization();
            app.MapControllerRoute("Default", "{controller=Admin}/{action=Index}/{id?}");
        }
    }
}

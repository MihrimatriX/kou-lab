using System;
using System.IO;
using System.Text.Encodings.Web;
using System.Text.Unicode;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using YazLab23.Models;

namespace YazLab23
{
    public static class Program
    {
        public static int Main(string[] args)
        {
            // Android emülatörü bilgisayarın localhost'una 10.0.2.2 adıyla gelir.
            return Sunucu.Calistir("YazLab23 API", 5050, args, Hizmetler, Hat, "10.0.2.2");
        }

        private static void Hizmetler(WebApplicationBuilder builder)
        {
            string veri = Path.Combine(builder.Environment.ContentRootPath, "App_Data");
            Directory.CreateDirectory(veri);
            builder.Services.AddDbContext<YazLab23Entities3>(o => o.UseSqlite($"Data Source={Path.Combine(veri, "YazLab23.db")}"));

            builder.Services.AddControllersWithViews().AddJsonOptions(o =>
            {
                // Android uygulaması alan adlarını C#'taki yazımıyla bekler (KullaniciAdi, FirmaAdi...).
                o.JsonSerializerOptions.PropertyNamingPolicy = null;
                o.JsonSerializerOptions.Encoder = JavaScriptEncoder.Create(UnicodeRanges.All);
            });

            // Şifre denemelerini yavaşlatır: aynı adresten dakikada en çok 10 giriş/kayıt.
            builder.Services.AddRateLimiter(o =>
            {
                o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
                o.AddPolicy("giris", context => RateLimitPartition.GetFixedWindowLimiter(
                    context.Connection.RemoteIpAddress?.ToString() ?? "",
                    _ => new FixedWindowRateLimiterOptions { PermitLimit = 10, Window = TimeSpan.FromMinutes(1) }));
            });
        }

        private static void Hat(WebApplication app)
        {
            using (var scope = app.Services.CreateScope())
            {
                scope.ServiceProvider.GetRequiredService<YazLab23Entities3>().OlusturVeDoldur();
            }

            app.UseStaticFiles();
            app.UseRouting();
            app.UseRateLimiter();
            app.MapControllerRoute("Default", "{controller=KampanyaG}/{action=Index}/{id?}");
        }
    }
}

using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Sockets;
using System.Text;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.HostFiltering;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace MuggleAnalyzerEngine
{
    /// <summary>
    /// Exe'yi kendi web sunucusu (Kestrel) olarak başlatır ve tarayıcıyı açar.
    /// Ayarlar appsettings.json içindedir; ortam değişkeni önceliklidir (ör. Sunucu__Port=8080).
    /// </summary>
    internal static class Sunucu
    {
        public static int Calistir(string ad, int varsayilanPort, string[] args,
            Action<WebApplicationBuilder> hizmetler, Action<WebApplication> hat, params string[] ekHostlar)
        {
            Console.OutputEncoding = Encoding.UTF8;
            if (!Console.IsOutputRedirected)
            {
                Console.Title = ad;
            }

            string url = null;
            try
            {
                // Üretilen exe kendi klasöründeki dosyaları, "dotnet run" ise proje klasörünü kullanır.
                string kok = AppContext.BaseDirectory;
                if (!Directory.Exists(Path.Combine(kok, "wwwroot")))
                {
                    kok = Directory.GetCurrentDirectory();
                }

                var builder = WebApplication.CreateBuilder(new WebApplicationOptions { Args = args, ContentRootPath = kok });
                builder.Logging.ClearProviders();
                builder.Logging.AddSimpleConsole();
                builder.Logging.SetMinimumLevel(LogLevel.Warning);

                string adresMetni = builder.Configuration["Sunucu:Adres"] ?? "127.0.0.1";
                if (!IPAddress.TryParse(adresMetni, out IPAddress adres))
                {
                    throw new InvalidOperationException($"appsettings.json: Sunucu:Adres bir IP adresi olmalı, okunan: {adresMetni}");
                }
                int port = builder.Configuration.GetValue("Sunucu:Port", varsayilanPort);
                bool yerel = IPAddress.IsLoopback(adres);
                bool tumAdresler = adres.Equals(IPAddress.Any) || adres.Equals(IPAddress.IPv6Any);
                url = "http://" + new IPEndPoint(tumAdresler ? IPAddress.Loopback : adres, port) + "/";

                builder.WebHost.ConfigureKestrel(k =>
                {
                    k.AddServerHeader = false;
                    k.Listen(adres, port);
                });
                // Yalnızca bu bilgisayara açıkken yabancı alan adlarıyla gelen istekler (DNS rebinding) reddedilir.
                string[] hostlar = yerel
                    ? new[] { "localhost", "127.0.0.1", "[::1]" }.Concat(ekHostlar).ToArray()
                    : new[] { "*" };
                builder.Services.Configure<HostFilteringOptions>(o => o.AllowedHosts = hostlar);

                hizmetler(builder);
                var app = builder.Build();

                app.UseExceptionHandler(hata => hata.Run(async context =>
                {
                    context.Response.ContentType = "text/html; charset=utf-8";
                    await context.Response.WriteAsync("<!DOCTYPE html><html lang=\"tr\"><meta charset=\"utf-8\"><title>Hata</title>" +
                        "<h1>Hata.</h1><h2>İsteğiniz işlenirken bir hata oluştu.</h2><p><a href=\"/\">Ana sayfa</a></p></html>");
                }));
                app.Use((context, sonraki) =>
                {
                    var baslik = context.Response.Headers;
                    baslik["X-Content-Type-Options"] = "nosniff";
                    baslik["X-Frame-Options"] = "DENY";
                    baslik["Referrer-Policy"] = "same-origin";
                    baslik["Content-Security-Policy"] = "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; " +
                        "object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'";
                    return sonraki(context);
                });
                hat(app);

                app.Lifetime.ApplicationStarted.Register(() =>
                {
                    Console.WriteLine($"{ad} çalışıyor: {url}");
                    if (!yerel)
                    {
                        Console.WriteLine($"Ağdaki diğer cihazlara da açık ({adres}:{port}).");
                    }
                    Console.WriteLine("Kapatmak için bu pencereyi kapatın.");
                    if (app.Configuration.GetValue("Sunucu:TarayiciAc", true))
                    {
                        try
                        {
                            Process.Start(new ProcessStartInfo(url) { UseShellExecute = true });
                        }
                        catch (Exception)
                        {
                            Console.WriteLine("Tarayıcı açılamadı; adresi elle yazın.");
                        }
                    }
                });
                app.Run();
                return 0;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"HATA: {ad} başlatılamadı.");
                if (ex is SocketException || ex is IOException && ex.InnerException != null)
                {
                    Console.WriteLine($"{url} adresi kullanılamıyor; program zaten açık olabilir.");
                    Console.WriteLine("Değilse appsettings.json içindeki Sunucu:Port değerini değiştirin.");
                }
                Console.WriteLine(ex.Message);
                if (!Console.IsInputRedirected)
                {
                    Console.WriteLine("Kapatmak için bir tuşa basın.");
                    Console.ReadKey(true);
                }
                return 1;
            }
        }
    }
}

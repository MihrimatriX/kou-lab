using MySqlConnector;
using System;
using System.IO;
using System.Text.Json;

namespace ELibrary
{
    /// <summary>
    /// MySQL bağlantı ayarları: önce ELIBRARY_DB_* ortam değişkenleri, yoksa exe'nin yanındaki appsettings.json.
    /// </summary>
    public static class Baglanti
    {
        public static MySqlConnection Olustur()
        {
            JsonElement ayar = default;
            string dosya = Path.Combine(AppContext.BaseDirectory, "appsettings.json");
            if (File.Exists(dosya))
            {
                using (JsonDocument json = JsonDocument.Parse(File.ReadAllText(dosya)))
                {
                    if (json.RootElement.TryGetProperty("Veritabani", out JsonElement bolum))
                    {
                        ayar = bolum.Clone();
                    }
                }
            }

            string Oku(string ortam, string ad, string varsayilan)
            {
                string deger = Environment.GetEnvironmentVariable("ELIBRARY_DB_" + ortam);
                if (!string.IsNullOrEmpty(deger)) return deger;
                return ayar.ValueKind == JsonValueKind.Object && ayar.TryGetProperty(ad, out JsonElement e) ? e.ToString() : varsayilan;
            }

            var baglantiMetni = new MySqlConnectionStringBuilder
            {
                Server = Oku("HOST", "Sunucu", "127.0.0.1"),
                Port = uint.Parse(Oku("PORT", "Port", "3306")),
                Database = Oku("NAME", "Ad", "yaz_lab"),
                UserID = Oku("USER", "Kullanici", "kou"),
                Password = Oku("PASSWORD", "Sifre", "kou_lab"),
                ConnectionTimeout = 5
            };
            return new MySqlConnection(baglantiMetni.ConnectionString);
        }

        public static string HataMetni(Exception ex)
        {
            switch ((ex as MySqlException)?.ErrorCode)
            {
                case MySqlErrorCode.UnableToConnectToHost:
                    return "MySQL sunucusuna ulaşılamadı. Sunucunun çalıştığını ve appsettings.json içindeki adresi kontrol edin.";
                case MySqlErrorCode.AccessDenied:
                case MySqlErrorCode.DatabaseAccessDenied:
                    return "Server Kullanıcı Adı ya da Parolası Hatalı (appsettings.json).";
                case MySqlErrorCode.UnknownDatabase:
                case MySqlErrorCode.NoSuchTable:
                    return "Veritabanı hazır değil. Database\\schema.sql dosyasını MySQL'de bir kez çalıştırın.";
                case MySqlErrorCode.DuplicateKeyEntry:
                    return "Böyle bir kullanıcı var !";
                default:
                    return "Veritabanı işlemi yapılamadı: " + ex.Message;
            }
        }
    }
}

using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using Microsoft.AspNetCore.Http;

namespace SahanaKutuphane
{
    /// <summary>
    /// Yüklenen dosya olduğu gibi saklanmaz: JPG/PNG olarak açılır, 250x375'e sığdırılıp
    /// sunucunun ürettiği bir adla yeniden kaydedilir.
    /// </summary>
    public static class ResimYukleyici
    {
        private const string Adres = "~/Uploads/Kitaplar/";
        private const int EnBuyukBoyut = 5 * 1024 * 1024;
        private const long EnBuyukPiksel = 40_000_000;

        public static string Kaydet(IFormFile dosya, string kok)
        {
            if (dosya.Length == 0 || dosya.Length > EnBuyukBoyut)
            {
                throw new InvalidDataException("Resim boş olamaz ve en fazla 5 MB olabilir.");
            }

            try
            {
                using (var akis = dosya.OpenReadStream())
                using (var kaynak = Image.FromStream(akis, false, false))
                {
                    bool jpg = kaynak.RawFormat.Equals(ImageFormat.Jpeg);
                    if (!jpg && !kaynak.RawFormat.Equals(ImageFormat.Png))
                    {
                        throw new InvalidDataException("Yalnızca JPG veya PNG resim yüklenebilir.");
                    }
                    if ((long)kaynak.Width * kaynak.Height > EnBuyukPiksel)
                    {
                        throw new InvalidDataException("Resmin çözünürlüğü çok yüksek.");
                    }

                    double oran = Math.Min(250.0 / kaynak.Width, 375.0 / kaynak.Height);
                    int en = Math.Max(1, (int)Math.Round(kaynak.Width * oran));
                    int boy = Math.Max(1, (int)Math.Round(kaynak.Height * oran));
                    using (var hedef = new Bitmap(en, boy))
                    {
                        using (var g = Graphics.FromImage(hedef))
                        {
                            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                            g.DrawImage(kaynak, 0, 0, en, boy);
                        }
                        string ad = Guid.NewGuid().ToString("N") + (jpg ? ".jpg" : ".png");
                        string klasor = Path.Combine(kok, "Uploads", "Kitaplar");
                        Directory.CreateDirectory(klasor);
                        hedef.Save(Path.Combine(klasor, ad), jpg ? ImageFormat.Jpeg : ImageFormat.Png);
                        return Adres + ad;
                    }
                }
            }
            // GDI+ bozuk dosyalarda bu türleri fırlatır.
            catch (Exception ex) when (ex is ArgumentException || ex is ExternalException || ex is OutOfMemoryException)
            {
                throw new InvalidDataException("Dosya geçerli bir JPG veya PNG resmi değil.", ex);
            }
        }

        public static void Sil(string resimUrl, string kok)
        {
            if (resimUrl == null || !resimUrl.StartsWith(Adres, StringComparison.Ordinal))
            {
                return;
            }
            string dosya = Path.Combine(kok, "Uploads", "Kitaplar", Path.GetFileName(resimUrl));
            if (File.Exists(dosya))
            {
                File.Delete(dosya);
            }
        }
    }
}

using System;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Sockets;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using HtmlAgilityPack;

namespace MuggleAnalyzerEngine
{
    /// <summary>
    /// Kullanıcının verdiği adresi indirir. Sunucu üzerinden yerel ağa ulaşılmasını (SSRF) önlemek için
    /// yalnızca genel IP adreslerine bağlanır; denetim bağlantı anında yapıldığından yönlendirmeler de kapsanır.
    /// </summary>
    public static class SayfaIndirici
    {
        private const int EnBuyukBoyut = 5 * 1024 * 1024;

        private static readonly IPNetwork[] OzelAglar = new[]
        {
            "0.0.0.0/8", "10.0.0.0/8", "100.64.0.0/10", "127.0.0.0/8", "169.254.0.0/16", "172.16.0.0/12",
            "192.0.0.0/24", "192.0.2.0/24", "192.88.99.0/24", "192.168.0.0/16", "198.18.0.0/15",
            "198.51.100.0/24", "203.0.113.0/24", "224.0.0.0/4", "240.0.0.0/4",
            "2001::/23", "2001:db8::/32", "2002::/16", "3fff::/20"
        }.Select(x => IPNetwork.Parse(x)).ToArray();

        private static readonly IPNetwork GenelIPv6 = IPNetwork.Parse("2000::/3");

        private static readonly HttpClient Istemci = IstemciOlustur();

        public static async Task<HtmlDocument> IndirAsync(string url)
        {
            url = url.Trim();
            if (!url.Contains("://"))
            {
                url = "https://" + url;
            }
            if (!Uri.TryCreate(url, UriKind.Absolute, out Uri adres) ||
                (adres.Scheme != Uri.UriSchemeHttp && adres.Scheme != Uri.UriSchemeHttps))
            {
                throw new InvalidOperationException("Geçerli bir http veya https adresi girin.");
            }

            try
            {
                using (var yanit = await Istemci.GetAsync(adres))
                {
                    if (!yanit.IsSuccessStatusCode)
                    {
                        throw new InvalidOperationException($"Site {(int)yanit.StatusCode} koduyla yanıt verdi.");
                    }
                    byte[] icerik = await yanit.Content.ReadAsByteArrayAsync();
                    var kodlama = KodlamaBul(yanit.Content.Headers.ContentType?.CharSet, icerik);
                    var belge = new HtmlDocument();
                    belge.Load(new MemoryStream(icerik), kodlama, true);
                    return belge;
                }
            }
            catch (TaskCanceledException ex)
            {
                throw new InvalidOperationException("Site zamanında yanıt vermedi.", ex);
            }
            catch (HttpRequestException ex) when (ex.HttpRequestError == HttpRequestError.ConfigurationLimitExceeded)
            {
                throw new InvalidOperationException("Sayfa çok büyük (en fazla 5 MB).", ex);
            }
        }

        private static HttpClient IstemciOlustur()
        {
            var istemci = new HttpClient(new SocketsHttpHandler
            {
                AutomaticDecompression = DecompressionMethods.All,
                ConnectTimeout = TimeSpan.FromSeconds(10),
                MaxAutomaticRedirections = 5,
                PooledConnectionLifetime = TimeSpan.FromMinutes(2),
                UseCookies = false,
                // Vekil sunucu kullanılırsa hedef IP denetlenemez.
                UseProxy = false,
                ConnectCallback = BaglanAsync
            })
            {
                Timeout = TimeSpan.FromSeconds(30),
                MaxResponseContentBufferSize = EnBuyukBoyut
            };
            istemci.DefaultRequestHeaders.UserAgent.ParseAdd("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36");
            return istemci;
        }

        private static async ValueTask<Stream> BaglanAsync(SocketsHttpConnectionContext context, CancellationToken iptal)
        {
            // Ad bir kez çözülür ve denetlenen adrese bağlanılır; sonradan değişen DNS kaydı işe yaramaz.
            var adresler = await Dns.GetHostAddressesAsync(context.DnsEndPoint.Host, iptal);
            var genel = adresler.Where(GenelAdresMi).ToArray();
            if (genel.Length == 0)
            {
                throw new InvalidOperationException("Yerel veya özel ağ adresleri analiz edilemez.");
            }

            var soket = new Socket(SocketType.Stream, ProtocolType.Tcp) { NoDelay = true };
            try
            {
                await soket.ConnectAsync(genel, context.DnsEndPoint.Port, iptal);
                return new NetworkStream(soket, true);
            }
            catch
            {
                soket.Dispose();
                throw;
            }
        }

        public static bool GenelAdresMi(IPAddress adres)
        {
            if (adres.IsIPv4MappedToIPv6)
            {
                adres = adres.MapToIPv4();
            }
            if (adres.AddressFamily == AddressFamily.InterNetworkV6 && !GenelIPv6.Contains(adres))
            {
                return false;
            }
            return !OzelAglar.Any(ag => ag.Contains(adres));
        }

        // Önce HTTP başlığındaki, yoksa sayfanın meta etiketindeki karakter kodlaması kullanılır.
        private static Encoding KodlamaBul(string charset, byte[] icerik)
        {
            if (!string.IsNullOrWhiteSpace(charset))
            {
                try
                {
                    return Encoding.GetEncoding(charset.Trim('"', '\'', ' '));
                }
                catch (ArgumentException)
                {
                    // Tanınmayan ad: meta etiketine bakılır.
                }
            }
            return new HtmlDocument().DetectEncoding(new MemoryStream(icerik)) ?? Encoding.UTF8;
        }
    }
}

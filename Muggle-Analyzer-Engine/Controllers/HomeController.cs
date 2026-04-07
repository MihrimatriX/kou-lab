using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using HtmlAgilityPack;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace MuggleAnalyzerEngine.Controllers
{
    public class HomeController : Controller
    {
        private readonly List<string> _sayfaStrings = new List<string>();
        private readonly List<string> _digerSayfaStrings = new List<string>();
        private readonly List<string> _sayfa1Keys = new List<string>();
        private readonly List<string> _sayfa2Keys = new List<string>();
        
        private readonly Dictionary<string, int> _sayfaCount = new Dictionary<string, int>();
        private readonly Dictionary<string, int> _digerSayfaCount = new Dictionary<string, int>();

        [HttpGet]
        public ActionResult Index()
        {
            return View("Index");
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Index(string urlFirst, string urlSecond)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(urlFirst))
                {
                    ModelState.AddModelError("urlFirst", "İlk URL boş olamaz.");
                    return View("Index");
                }

                ViewBag.uriFirst = urlFirst;

                // İlk sayfayı analiz et
                var firstPageAnalysis = AnalyzeWebsite(urlFirst);
                ViewBag.data = firstPageAnalysis.Words;
                ViewBag.count = firstPageAnalysis.Counts;

                // İkinci sayfa varsa analiz et
                if (!string.IsNullOrWhiteSpace(urlSecond))
                {
                    ViewBag.uriSecond = urlSecond;
                    var secondPageAnalysis = AnalyzeWebsite(urlSecond);
                    ViewBag.data2 = secondPageAnalysis.Words;
                    ViewBag.count2 = secondPageAnalysis.Counts;

                    // Keywords hesapla
                    var firstKeywords = ExtractKeywords(firstPageAnalysis.WordCounts);
                    var secondKeywords = ExtractKeywords(secondPageAnalysis.WordCounts);
                    
                    ViewBag.sayfa1Keyleri = firstKeywords;
                    ViewBag.sayfa2Keyleri = secondKeywords;

                    // Benzerlik oranını hesapla
                    int benzerlikOrani = CalculateSimilarity(firstKeywords, secondKeywords);
                    ViewBag.benzerOrani = benzerlikOrani;
                }
                else
                {
                    // Sadece ilk sayfa için keywords
                    var firstKeywords = ExtractKeywords(firstPageAnalysis.WordCounts);
                    ViewBag.sayfa1Keyleri = firstKeywords;
                    ViewBag.benzerOrani = 0;
                }

                return View("ResultPage");
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", $"Bir hata oluştu: {ex.Message}");
                return View("Index");
            }
        }

        /// <summary>
        /// Web sitesini analiz eder ve kelime frekanslarını hesaplar
        /// </summary>
        private WebsiteAnalysis AnalyzeWebsite(string url)
        {
            try
            {
                if (!Uri.IsWellFormedUriString(url, UriKind.Absolute))
                {
                    if (!url.StartsWith("http://") && !url.StartsWith("https://"))
                        url = "https://" + url;
                }

                using (var client = new WebClient())
                {
                    client.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36");
                    string html = client.DownloadString(url);

                    var document = new HtmlDocument();
                    document.LoadHtml(html);

                    // Tüm metin içeriğini al
                    var textContent = ExtractTextContent(document);
                    
                    // Kelimeleri ayır ve say
                    var wordCounts = CountWords(textContent);

                    return new WebsiteAnalysis
                    {
                        Words = wordCounts.Keys.ToList(),
                        Counts = wordCounts.Values.ToArray(),
                        WordCounts = wordCounts
                    };
                }
            }
            catch (Exception ex)
            {
                throw new Exception($"Web sitesi analiz edilemedi: {ex.Message}", ex);
            }
        }

        /// <summary>
        /// HTML dökümanından metin içeriğini çıkarır
        /// </summary>
        private string ExtractTextContent(HtmlDocument document)
        {
            // Script ve style etiketlerini kaldır
            var scriptNodes = document.DocumentNode.SelectNodes("//script | //style");
            if (scriptNodes != null)
            {
                foreach (var node in scriptNodes)
                    node.Remove();
            }

            // Tüm metin içeriğini al
            return document.DocumentNode.InnerText;
        }

        /// <summary>
        /// Metindeki kelimeleri sayar
        /// </summary>
        private Dictionary<string, int> CountWords(string text)
        {
            var wordCounts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            
            // Türkçe karakterleri normalize et
            text = text.ToLowerInvariant();
            
            // Kelimeleri ayır (daha kapsamlı ayırıcılar)
            var separators = new[] { ' ', '\t', '\n', '\r', '.', ',', ';', ':', '!', '?', 
                                   '(', ')', '[', ']', '{', '}', '"', '\'', '-', '_', 
                                   '+', '=', '*', '/', '\\', '|', '<', '>', '@', '#', 
                                   '$', '%', '^', '&', '~', '`' };

            var words = text.Split(separators, StringSplitOptions.RemoveEmptyEntries)
                           .Where(w => w.Length > 2 && !IsStopWord(w))
                           .Select(w => w.Trim());

            foreach (var word in words)
            {
                if (wordCounts.ContainsKey(word))
                    wordCounts[word]++;
                else
                    wordCounts[word] = 1;
            }

            return wordCounts;
        }

        /// <summary>
        /// Stop words kontrolü (Türkçe)
        /// </summary>
        private bool IsStopWord(string word)
        {
            var stopWords = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
            {
                "ve", "veya", "ile", "için", "bir", "bu", "şu", "o", "ben", "sen", "biz", "siz", "onlar",
                "var", "yok", "olan", "oldu", "olacak", "olmuş", "olmuştu", "olacaktı", "olur", "olurdu",
                "gibi", "kadar", "daha", "en", "çok", "az", "bile", "da", "de", "den", "dan", "e", "a",
                "için", "göre", "karşı", "doğru", "yanında", "altında", "üstünde", "arasında", "içinde",
                "dışında", "sonra", "önce", "beri", "kadar", "dolayı", "rağmen", "karşın", "göre", "üzere"
            };

            return stopWords.Contains(word);
        }

        /// <summary>
        /// Anahtar kelimeleri çıkarır (frekansı 5'ten büyük olanlar)
        /// </summary>
        private List<string> ExtractKeywords(Dictionary<string, int> wordCounts)
        {
            return wordCounts
                .Where(kvp => kvp.Value > 5)
                .OrderByDescending(kvp => kvp.Value)
                .Select(kvp => kvp.Key)
                .ToList();
        }

        /// <summary>
        /// İki kelime listesi arasındaki benzerlik oranını hesaplar
        /// </summary>
        private int CalculateSimilarity(List<string> keywords1, List<string> keywords2)
        {
            if (keywords1 == null || keywords2 == null || !keywords1.Any() || !keywords2.Any())
                return 0;

            var set1 = new HashSet<string>(keywords1, StringComparer.OrdinalIgnoreCase);
            var set2 = new HashSet<string>(keywords2, StringComparer.OrdinalIgnoreCase);
            
            var intersection = set1.Intersect(set2).Count();
            var union = set1.Union(set2).Count();

            if (union == 0) return 0;

            return (int)Math.Round((double)intersection / union * 100);
        }

        /// <summary>
        /// Web sitesi analiz sonuçları için model
        /// </summary>
        private class WebsiteAnalysis
        {
            public List<string> Words { get; set; } = new List<string>();
            public int[] Counts { get; set; } = new int[0];
            public Dictionary<string, int> WordCounts { get; set; } = new Dictionary<string, int>();
        }
    }
}
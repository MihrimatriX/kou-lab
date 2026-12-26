using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using HtmlAgilityPack;
using Microsoft.AspNetCore.Mvc;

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

        private static readonly HashSet<string> StopWords = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "ve", "veya", "ile", "için", "bir", "bu", "şu", "o", "ben", "sen", "biz", "siz", "onlar",
            "var", "yok", "olan", "oldu", "olacak", "olmuş", "olmuştu", "olacaktı", "olur", "olurdu",
            "gibi", "kadar", "daha", "en", "çok", "az", "bile", "da", "de", "den", "dan", "e", "a",
            "için", "göre", "karşı", "doğru", "yanında", "altında", "üstünde", "arasında", "içinde",
            "dışında", "sonra", "önce", "beri", "kadar", "dolayı", "rağmen", "karşın", "göre", "üzere"
        };

        [HttpGet]
        public ActionResult Index()
        {
            return View("Index");
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> Index(string urlFirst, string urlSecond)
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
                var firstPageAnalysis = await AnalyzeWebsite(urlFirst);
                ViewBag.data = firstPageAnalysis.Words;
                ViewBag.count = firstPageAnalysis.Counts;

                // İkinci sayfa varsa analiz et
                if (!string.IsNullOrWhiteSpace(urlSecond))
                {
                    ViewBag.uriSecond = urlSecond;
                    var secondPageAnalysis = await AnalyzeWebsite(urlSecond);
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
        private async Task<WebsiteAnalysis> AnalyzeWebsite(string url)
        {
            try
            {
                var document = await SayfaIndirici.IndirAsync(url);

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
            return StopWords.Contains(word);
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
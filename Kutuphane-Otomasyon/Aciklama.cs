using System.Collections.Generic;
using Ganss.Xss;
using Microsoft.AspNetCore.Html;

namespace SahanaKutuphane
{
    /// <summary>
    /// Kitap açıklaması editörden HTML olarak gelir; sayfaya yazılmadan önce izin verilen etiketlere indirgenir.
    /// </summary>
    public static class Aciklama
    {
        private static readonly HtmlSanitizer Temizleyici = new HtmlSanitizer(new HtmlSanitizerOptions
        {
            AllowedTags = new HashSet<string>
            {
                "p", "br", "hr", "strong", "b", "em", "i", "u", "s", "a", "ul", "ol", "li", "blockquote",
                "h1", "h2", "h3", "h4", "figure", "table", "thead", "tbody", "tr", "th", "td"
            },
            AllowedAttributes = new HashSet<string> { "href", "title", "colspan", "rowspan" }
        });

        public static IHtmlContent Html(string metin)
        {
            return new HtmlString(Temizleyici.Sanitize(metin ?? ""));
        }
    }
}

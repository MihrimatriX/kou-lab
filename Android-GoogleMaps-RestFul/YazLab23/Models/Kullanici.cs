namespace YazLab23.Models
{
    using System.ComponentModel.DataAnnotations;
    using System.Text.Json.Serialization;

    public partial class Kullanici
    {
        public int KullaniciID { get; set; }

        [Required(ErrorMessage = "Kullanıcı adı boş olamaz.")]
        [StringLength(50, ErrorMessage = "Kullanıcı adı en fazla 50 karakter olabilir.")]
        public string KullaniciAdi { get; set; }

        // PBKDF2 özeti saklanır (Sifreleme.cs); JSON yanıtlarına hiçbir zaman yazılmaz.
        [JsonIgnore]
        [StringLength(255)]
        public string Kullanicisifre { get; set; }
    }

    /// <summary>POST api/Kullanici, PUT api/Kullanici/{id} ve POST api/Kullanici/giris gövdesi.</summary>
    public class KullaniciIstek
    {
        [Required(ErrorMessage = "Kullanıcı adı boş olamaz.")]
        [StringLength(50, ErrorMessage = "Kullanıcı adı en fazla 50 karakter olabilir.")]
        public string KullaniciAdi { get; set; }

        [Required(ErrorMessage = "Şifre boş olamaz.")]
        [StringLength(50, ErrorMessage = "Şifre en fazla 50 karakter olabilir.")]
        public string Kullanicisifre { get; set; }
    }
}

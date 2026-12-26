namespace SahanaKutuphane.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Kitap")]
    public partial class Kitap
    {
        public int KitapId { get; set; }

        [Required(ErrorMessage = "Kitap adı boş olamaz.")]
        [StringLength(50, ErrorMessage = "Kitap adı en fazla 50 karakter olabilir.")]
        public string KitapAd { get; set; }

        [StringLength(30, ErrorMessage = "ISBN en fazla 30 karakter olabilir.")]
        public string KitapISBN { get; set; }

        [Required]
        [StringLength(250)]
        public string KitapResimURL { get; set; }

        public string KitapAciklama { get; set; }

        [Column(TypeName = "date")]
        public DateTime? AlmaTarih { get; set; }

        [Column(TypeName = "date")]
        public DateTime? GetirmeTarih { get; set; }

        public int? Kullanımda { get; set; }

        // Kitabı üzerinde bulunduran üye
        public int? UyeId { get; set; }

        public virtual Uye Uye { get; set; }
    }
}

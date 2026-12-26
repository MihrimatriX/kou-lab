namespace YazLab23.Models
{
    using System;
    using System.ComponentModel.DataAnnotations;

    public partial class Kampanya
    {
        [Key]
        public int FirmaID { get; set; }

        [StringLength(50)]
        public string FirmaAdi { get; set; }

        [Required]
        public Nullable<int> FirmaLokasyonX { get; set; }

        [Required]
        public Nullable<int> FirmaLokasyonY { get; set; }

        [StringLength(50)]
        public string KampanyaIcerik { get; set; }

        [Required]
        public Nullable<int> KampanyaSuresi { get; set; }

        [StringLength(50)]
        public string KampanyaTarih { get; set; }

        [StringLength(50)]
        public string Tur { get; set; }
    }
}

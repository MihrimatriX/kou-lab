namespace SahanaKutuphane.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Admin")]
    public partial class Admin
    {
        public int AdminId { get; set; }

        [Required]
        [StringLength(50)]
        public string AdminAd { get; set; }

        [Required]
        [StringLength(255)] // PBKDF2 özeti
        public string AdminSifre { get; set; }

        public int UyeId { get; set; }

        public virtual Uye Uye { get; set; }
    }
}

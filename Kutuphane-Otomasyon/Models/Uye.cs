namespace SahanaKutuphane.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Uye")]
    public partial class Uye
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public Uye()
        {
            Admin = new HashSet<Admin>();
            Kitap = new HashSet<Kitap>();
        }

        public int UyeId { get; set; }

        [Required]
        [StringLength(50)]
        public string UyeAd { get; set; }

        [Required]
        [StringLength(255)] // PBKDF2 özeti
        public string UyeSifre { get; set; }

        [StringLength(10)]
        public string CezaliKitap { get; set; }

        [StringLength(10)]
        public string UyeFoto { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Admin> Admin { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Kitap> Kitap { get; set; }
    }
}

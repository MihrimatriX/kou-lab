using System;
using System.Security.Cryptography;

namespace SahanaKutuphane
{
    /// <summary>
    /// Şifreler düz metin saklanmaz: PBKDF2-SHA256, "pbkdf2$tur$tuz$özet" biçiminde.
    /// </summary>
    public static class Sifreleme
    {
        private const int Tur = 600000;

        public static string Ozetle(string sifre)
        {
            byte[] tuz = RandomNumberGenerator.GetBytes(16);
            byte[] ozet = Rfc2898DeriveBytes.Pbkdf2(sifre, tuz, Tur, HashAlgorithmName.SHA256, 32);
            return $"pbkdf2${Tur}${Convert.ToBase64String(tuz)}${Convert.ToBase64String(ozet)}";
        }

        public static bool Dogrula(string sifre, string kayit)
        {
            string[] parca = (kayit ?? "").Split('$');
            if (sifre == null || parca.Length != 4 || parca[0] != "pbkdf2" || !int.TryParse(parca[1], out int tur))
            {
                return false;
            }
            byte[] beklenen = Convert.FromBase64String(parca[3]);
            byte[] bulunan = Rfc2898DeriveBytes.Pbkdf2(sifre, Convert.FromBase64String(parca[2]), tur, HashAlgorithmName.SHA256, beklenen.Length);
            return CryptographicOperations.FixedTimeEquals(beklenen, bulunan);
        }
    }
}

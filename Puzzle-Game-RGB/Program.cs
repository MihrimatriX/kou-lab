using System;
using System.Windows.Forms;

namespace YazLab21
{
    internal static class Program
    {
        [STAThread]
        private static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            // .NET'in yeni varsayılan yazı tipi (Segoe UI 9) form ölçülerini büyütür; tasarımdaki yazı tipi korunur.
            Application.SetDefaultFont(new System.Drawing.Font("Microsoft Sans Serif", 8.25F));
            Application.Run(new Form1());
        }
    }
}

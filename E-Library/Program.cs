using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace ELibrary
{
    public class Program
    {
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            // .NET'in yeni varsayılan yazı tipi (Segoe UI 9) form ölçülerini büyütür; tasarımdaki yazı tipi korunur.
            Application.SetDefaultFont(new System.Drawing.Font("Microsoft Sans Serif", 8.25F));
            Application.Run(new Login_Window());
        }
    }
}
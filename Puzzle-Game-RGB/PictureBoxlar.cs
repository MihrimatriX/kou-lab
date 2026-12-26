using System.ComponentModel;
using System.Windows.Forms;

namespace YazLab21
{
    public class PictureBoxlar : PictureBox
    {
        [DesignerSerializationVisibility(DesignerSerializationVisibility.Hidden)]
        public int Index { get; set; }
        [DesignerSerializationVisibility(DesignerSerializationVisibility.Hidden)]
        public int ImageIndex { get; set; }
    }
}

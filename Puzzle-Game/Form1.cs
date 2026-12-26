using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Windows.Forms;
using Image = System.Drawing.Image;

namespace Puzzle_Oyunu
{
    public partial class Form1 : System.Windows.Forms.Form
    {
        #region Constants
        private const int PUZZLE_SIZE = 4;
        private const int TOTAL_PIECES = 16;
        private const int INITIAL_POINT = 60;
        private const int POINT_INCREMENT = 4;
        private const int POINT_DECREMENT = 8;
        private const int MAX_POINT = 100;
        private const int MIN_POINT = 0;
        #endregion

        #region Fields
        private string filepath;
        private Bitmap[,] originalImage;
        private Bitmap[,] randomImage;
        private Bitmap[,] tempImage;
        private int correctPieces;
        private int previousCorrectPieces;
        private int currentPoint;
        private int selectedPiecesCount;
        private string scoreFilePath;
        private PictureBox[] pictureBoxes;
        #endregion

        public Form1()
        {
            InitializeComponent();
            InitializeFields();
        }

        private void InitializeFields()
        {
            originalImage = new Bitmap[PUZZLE_SIZE, PUZZLE_SIZE];
            randomImage = new Bitmap[PUZZLE_SIZE, PUZZLE_SIZE];
            tempImage = new Bitmap[PUZZLE_SIZE, PUZZLE_SIZE];
            currentPoint = INITIAL_POINT;
            scoreFilePath = Path.Combine(Application.StartupPath, "enyuksekskor.txt");
            
            // PictureBox dizisini oluştur
            pictureBoxes = new PictureBox[TOTAL_PIECES]
            {
                pictureBox, pictureBox1, pictureBox2, pictureBox3,
                pictureBox4, pictureBox5, pictureBox6, pictureBox7,
                pictureBox8, pictureBox9, pictureBox10, pictureBox11,
                pictureBox12, pictureBox13, pictureBox14, pictureBox15
            };
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                components?.Dispose();
                DisposeImages();
            }
            base.Dispose(disposing);
        }

        private void DisposeImages()
        {
            // Silinen resimler ekranda kalırsa yeniden çizimde uygulama çöker
            foreach (PictureBox kutu in pictureBoxes)
            {
                kutu.Image = null;
            }

            for (int i = 0; i < PUZZLE_SIZE; i++)
            {
                for (int j = 0; j < PUZZLE_SIZE; j++)
                {
                    originalImage[i, j]?.Dispose();
                    randomImage[i, j]?.Dispose();
                    tempImage[i, j]?.Dispose();
                }
            }
        }

        private void mixbutton_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(filepath))
            {
                MessageBox.Show("Öncelikle Resim Seçmeniz Gereklidir!!!", "Uyarı", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            try
            {
                using (Image sourceImage = Image.FromFile(filepath))
                {
                    // Önceki resimleri temizle
                    DisposeImages();

                    int pieceWidth = sourceImage.Width / PUZZLE_SIZE;
                    int pieceHeight = sourceImage.Height / PUZZLE_SIZE;
                    if (pieceWidth == 0 || pieceHeight == 0)
                    {
                        throw new InvalidOperationException("Resim çok küçük.");
                    }

                    // Resmi parçalara böl
                    for (int i = 0; i < PUZZLE_SIZE; i++)
                    {
                        for (int j = 0; j < PUZZLE_SIZE; j++)
                        {
                            originalImage[i, j] = new Bitmap(pieceWidth, pieceHeight);
                            using (Graphics g = Graphics.FromImage(originalImage[i, j]))
                            {
                                g.DrawImage(sourceImage,
                                    new Rectangle(0, 0, pieceWidth, pieceHeight),
                                    new Rectangle(j * pieceWidth, i * pieceHeight, pieceWidth, pieceHeight),
                                    GraphicsUnit.Pixel);
                            }
                        }
                    }
                }

                currentPoint = INITIAL_POINT;
                previousCorrectPieces = 0;
                ShufflePieces();
                UpdatePictureBoxes();
                CheckPuzzleState();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Resim yüklenirken hata oluştu: {ex.Message}", "Hata", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void ShufflePieces()
        {
            // Fisher-Yates shuffle algoritması kullanarak daha verimli karıştırma
            List<Bitmap> pieces = new List<Bitmap>(TOTAL_PIECES);
            for (int i = 0; i < PUZZLE_SIZE; i++)
            {
                for (int j = 0; j < PUZZLE_SIZE; j++)
                {
                    pieces.Add(originalImage[i, j]);
                }
            }

            Random rand = new Random();
            int attempts = 0;
            const int maxAttempts = 100; // Sonsuz döngüyü önlemek için

            do
            {
                // Fisher-Yates shuffle
                for (int i = pieces.Count - 1; i > 0; i--)
                {
                    int j = rand.Next(i + 1);
                    Bitmap temp = pieces[i];
                    pieces[i] = pieces[j];
                    pieces[j] = temp;
                }

                // Karıştırılmış parçaları randomImage'e yerleştir
                int index = 0;
                for (int i = 0; i < PUZZLE_SIZE; i++)
                {
                    for (int j = 0; j < PUZZLE_SIZE; j++)
                    {
                        randomImage[i, j] = pieces[index++];
                    }
                }
                attempts++;
            } 
            while (IsPuzzleSolved() && attempts < maxAttempts); // Çözülmüş durumda tekrar karıştır
        }

        private void UpdatePictureBoxes()
        {
            int index = 0;
            for (int i = 0; i < PUZZLE_SIZE; i++)
            {
                for (int j = 0; j < PUZZLE_SIZE; j++)
                {
                    pictureBoxes[index++].Image = randomImage[i, j];
                }
            }
        }

        private void CheckPuzzleState()
        {
            correctPieces = CountCorrectPieces();
            UpdateLabels();

            if (correctPieces == 0)
            {
                // Eğer hiç doğru parça yoksa tekrar karıştır
                // (Sadece ilk başlatmada, oyun sırasında değil)
                int maxRetries = 50;
                int retryCount = 0;
                
                while (correctPieces == 0 && retryCount < maxRetries)
                {
                    ShufflePieces();
                    UpdatePictureBoxes();
                    correctPieces = CountCorrectPieces();
                    retryCount++;
                }
                
                if (correctPieces == 0)
                {
                    MessageBox.Show("Teknik bir sorun oluştu. Lütfen tekrar deneyiniz!", "Uyarı",
                        MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
            }
            else if (correctPieces == TOTAL_PIECES)
            {
                MessageBox.Show($"Mükemmel! Tüm parça yerinde!\nPuanınız: {currentPoint}", "Tebrikler!",
                    MessageBoxButtons.OK, MessageBoxIcon.Exclamation);
                SaveScore();
                Application.Exit();
            }
            else
            {
                UpdateScore();
            }
        }

        private int CountCorrectPieces()
        {
            int count = 0;
            for (int i = 0; i < PUZZLE_SIZE; i++)
            {
                for (int j = 0; j < PUZZLE_SIZE; j++)
                {
                    if (AreBitmapsEqual(randomImage[i, j], originalImage[i, j]))
                    {
                        count++;
                    }
                }
            }
            return count;
        }

        private bool AreBitmapsEqual(Bitmap bmp1, Bitmap bmp2)
        {
            if (bmp1 == null || bmp2 == null) return false;
            if (bmp1.Size != bmp2.Size) return false;

            // Hızlı pixel karşılaştırması için örnekleme yapıyoruz
            // Her 10. pikseli kontrol ederek performansı artırıyoruz
            int step = Math.Max(1, Math.Min(bmp1.Width, bmp1.Height) / 10);
            
            for (int x = 0; x < bmp1.Width; x += step)
            {
                for (int y = 0; y < bmp1.Height; y += step)
                {
                    if (bmp1.GetPixel(x, y) != bmp2.GetPixel(x, y))
                    {
                        return false;
                    }
                }
            }
            return true;
        }

        private bool IsPuzzleSolved()
        {
            return CountCorrectPieces() == TOTAL_PIECES;
        }

        private void UpdateLabels()
        {
            rightlabel.Text = $"Yerinde olan parça adedi : {correctPieces}";
            pointLabel.Text = $"Güncel Puanınız : {currentPoint}";
        }

        private void UpdateScore()
        {
            if (previousCorrectPieces < correctPieces)
            {
                currentPoint = Math.Min(currentPoint + POINT_INCREMENT, MAX_POINT);
            }
            else if (previousCorrectPieces > correctPieces)
            {
                currentPoint = Math.Max(currentPoint - POINT_DECREMENT, MIN_POINT);
            }

            previousCorrectPieces = correctPieces;
            UpdateLabels();
            FindMaxScore();
        }

        private void FindMaxScore()
        {
            try
            {
                if (!File.Exists(scoreFilePath))
                {
                    maxpointLabel.Text = "En Yüksek Puan : 0";
                    return;
                }

                var scores = File.ReadAllLines(scoreFilePath)
                    .Select(line => int.TryParse(line, out int score) ? score : 0)
                    .Where(score => score > 0);

                int maxScore = scores.Any() ? scores.Max() : 0;
                maxpointLabel.Text = $"En Yüksek Puan : {maxScore}";
            }
            catch (Exception)
            {
                maxpointLabel.Text = "En Yüksek Puan : 0";
            }
        }

        private void chooseImage_Click(object sender, EventArgs e)
        {
            using (OpenFileDialog dialog = new OpenFileDialog())
            {
                dialog.Filter = "Resim Dosyaları|*.jpg;*.jpeg;*.png;*.bmp|Tüm Dosyalar|*.*";
                dialog.InitialDirectory = ".";
                dialog.Title = "Puzzle için Resim Seçin";

                if (dialog.ShowDialog() == DialogResult.OK)
                {
                    filepath = dialog.FileName;
                    mixbutton.Enabled = true;
                }
            }
        }

        private void SaveScore()
        {
            try
            {
                File.AppendAllText(scoreFilePath, $"{currentPoint}{Environment.NewLine}");
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Skor kaydedilirken bir hata oluştu: {ex.Message}", "Hata",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void SwapSelectedPieces()
        {
            var selectedPositions = new List<(int row, int col)>();
            
            for (int i = 0; i < PUZZLE_SIZE; i++)
            {
                for (int j = 0; j < PUZZLE_SIZE; j++)
                {
                    if (tempImage[i, j] != null)
                    {
                        selectedPositions.Add((i, j));
                    }
                }
            }

            if (selectedPositions.Count == 2)
            {
                var (row1, col1) = selectedPositions[0];
                var (row2, col2) = selectedPositions[1];

                // Parçaları değiştir
                Bitmap temp = randomImage[row1, col1];
                randomImage[row1, col1] = randomImage[row2, col2];
                randomImage[row2, col2] = temp;

                selectedPiecesCount = 0;
                ClearTempImage();
                UpdatePictureBoxes();
                CheckPuzzleState();
            }
        }

        private void ClearTempImage()
        {
            for (int i = 0; i < PUZZLE_SIZE; i++)
            {
                for (int j = 0; j < PUZZLE_SIZE; j++)
                {
                    tempImage[i, j] = null;
                }
            }
        }

        private void HandlePictureBoxClick(int index)
        {
            int row = index / PUZZLE_SIZE;
            int col = index % PUZZLE_SIZE;

            if (tempImage[row, col] == null)
            {
                tempImage[row, col] = randomImage[row, col];
                selectedPiecesCount++;

                if (selectedPiecesCount == 2)
                {
                    SwapSelectedPieces();
                }
            }
            else
            {
                // Aynı parçaya tekrar tıklandığında seçimi iptal et
                tempImage[row, col] = null;
                selectedPiecesCount--;
            }
        }

        #region PictureBox Event Handlers
        private void pictureBox_Click(object sender, EventArgs e) => HandlePictureBoxClick(0);
        private void pictureBox1_Click(object sender, EventArgs e) => HandlePictureBoxClick(1);
        private void pictureBox2_Click(object sender, EventArgs e) => HandlePictureBoxClick(2);
        private void pictureBox3_Click(object sender, EventArgs e) => HandlePictureBoxClick(3);
        private void pictureBox4_Click(object sender, EventArgs e) => HandlePictureBoxClick(4);
        private void pictureBox5_Click(object sender, EventArgs e) => HandlePictureBoxClick(5);
        private void pictureBox6_Click(object sender, EventArgs e) => HandlePictureBoxClick(6);
        private void pictureBox7_Click(object sender, EventArgs e) => HandlePictureBoxClick(7);
        private void pictureBox8_Click(object sender, EventArgs e) => HandlePictureBoxClick(8);
        private void pictureBox9_Click(object sender, EventArgs e) => HandlePictureBoxClick(9);
        private void pictureBox10_Click(object sender, EventArgs e) => HandlePictureBoxClick(10);
        private void pictureBox11_Click(object sender, EventArgs e) => HandlePictureBoxClick(11);
        private void pictureBox12_Click(object sender, EventArgs e) => HandlePictureBoxClick(12);
        private void pictureBox13_Click(object sender, EventArgs e) => HandlePictureBoxClick(13);
        private void pictureBox14_Click(object sender, EventArgs e) => HandlePictureBoxClick(14);
        private void pictureBox15_Click(object sender, EventArgs e) => HandlePictureBoxClick(15);
        #endregion

        private void Form1_Load(object sender, EventArgs e)
        {
            FindMaxScore();
            UpdateLabels();
            mixbutton.Enabled = false;
        }
    }
}

 
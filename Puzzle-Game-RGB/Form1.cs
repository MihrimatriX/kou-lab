using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Windows.Forms;
using Microsoft.VisualBasic;

namespace YazLab21
{
    public partial class Form1 : Form
    {
        #region Constants

        private const int PUZZLE_SIZE = 4; // 4x4 puzzle
        private const int TOTAL_PIECES = 16; // PUZZLE_SIZE * PUZZLE_SIZE
        private const int INITIAL_SCORE = 100;
        private const int SCORE_PENALTY = 5;
        private const int CORRECT_PIECES_REQUIRED = 2; // Kaç parça doğru yerde olmalı
        private const string SCORE_FILE_NAME = "score.txt";

        #endregion

        #region Private Fields

        private string _playerName;
        private Image _sourceImage;
        private PictureBox _fullPictureBox;
        private PictureBoxlar[] _puzzlePieces;
        private Image[] _pieceImages;
        private int[] _frameIndices;
        private int _currentScore;
        private PictureBoxlar _firstSelectedPiece;
        private PictureBoxlar _secondSelectedPiece;
        private readonly Random _random = new Random();

        #endregion

        #region Constructor

        public Form1()
        {
            InitializeComponent();
            InitializeGame();
        }

        private void InitializeGame()
        {
            string input = Interaction.InputBox("İsminiz:", "İsminiz", "Örn:Ali");
            _playerName = string.IsNullOrWhiteSpace(input) ? "Oyuncu" : input;
            LoadHighScore();
        }

        #endregion

        #region Event Handlers

        private void Kapat_Click(object sender, EventArgs e)
        {
            Application.Exit();
        }

        private void OpenFile_Click(object sender, EventArgs e)
        {
            using (OpenFileDialog dialog = new OpenFileDialog())
            {
                dialog.Filter = "Resim Dosyaları|*.jpg;*.jpeg;*.png;*.bmp;*.gif|Tüm Dosyalar|*.*";
                dialog.Title = "Puzzle için bir resim seçin";

                if (dialog.ShowDialog() == DialogResult.OK)
                {
                    LoadImage(dialog.FileName);
                }
            }
        }

        private void Shuffle_Click(object sender, EventArgs e)
        {
            CreatePuzzle();
        }

        public void PuzzlePiece_Click(object sender, EventArgs e)
        {
            PictureBoxlar clickedPiece = sender as PictureBoxlar;
            if (clickedPiece == null) return;

            if (_firstSelectedPiece == null)
            {
                _firstSelectedPiece = clickedPiece;
                _firstSelectedPiece.BorderStyle = BorderStyle.Fixed3D;
            }
            else if (_secondSelectedPiece == null)
            {
                _secondSelectedPiece = clickedPiece;
                _firstSelectedPiece.BorderStyle = BorderStyle.FixedSingle;
                _secondSelectedPiece.BorderStyle = BorderStyle.Fixed3D;
                SwapPieces(_firstSelectedPiece, _secondSelectedPiece);
                ResetSelection();
            }
            else
            {
                _firstSelectedPiece = _secondSelectedPiece;
                _firstSelectedPiece.BorderStyle = BorderStyle.FixedSingle;
                _secondSelectedPiece = clickedPiece;
                _secondSelectedPiece.BorderStyle = BorderStyle.Fixed3D;
                SwapPieces(_firstSelectedPiece, _secondSelectedPiece);
            }
        }

        #endregion

        #region Image Loading

        private void LoadImage(string filePath)
        {
            try
            {
                ResetScore();
                // Önce yeni resim okunur: dosya bozuksa ekrandaki eski resim geçerli kalır
                Bitmap yeniResim = CreateResizedBitmap(filePath);
                Image eskiResim = _sourceImage;
                _sourceImage = yeniResim;
                CreateFullPictureBox();
                DisposeImage(ref eskiResim);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Resim yüklenirken hata oluştu: {ex.Message}", "Hata", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private Bitmap CreateResizedBitmap(string filePath)
        {
            using (Image originalImage = Image.FromFile(filePath))
            {
                Bitmap resizedBitmap = new Bitmap(groupBoxPuzzle.Width, groupBoxPuzzle.Height);
                using (Graphics graphics = Graphics.FromImage(resizedBitmap))
                {
                    graphics.Clear(Color.White);
                    graphics.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
                    graphics.DrawImage(originalImage, new Rectangle(0, 0, groupBoxPuzzle.Width, groupBoxPuzzle.Height));
                }
                return resizedBitmap;
            }
        }

        private void CreateFullPictureBox()
        {
            if (_fullPictureBox == null)
            {
                _fullPictureBox = new PictureBox
                {
                    Width = groupBoxPuzzle.Width,
                    Height = groupBoxPuzzle.Height,
                    SizeMode = PictureBoxSizeMode.StretchImage
                };
                groupBoxPuzzle.Controls.Add(_fullPictureBox);
            }
            _fullPictureBox.Image = _sourceImage;
        }

        #endregion

        #region Puzzle Creation

        private void CreatePuzzle()
        {
            if (_sourceImage == null)
            {
                MessageBox.Show("Önce bir resim yükleyin!", "Uyarı", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            RemoveFullPictureBox();
            InitializePuzzleArrays();
            CreatePuzzlePieces();
            ShufflePieces();
            HighlightFramePieces();
        }

        private void RemoveFullPictureBox()
        {
            if (_fullPictureBox != null)
            {
                groupBoxPuzzle.Controls.Remove(_fullPictureBox);
                _fullPictureBox.Dispose();
                _fullPictureBox = null;
            }
        }

        private void InitializePuzzleArrays()
        {
            if (_puzzlePieces == null)
            {
                _puzzlePieces = new PictureBoxlar[TOTAL_PIECES];
                _pieceImages = new Image[TOTAL_PIECES];
            }
        }

        private void CreatePuzzlePieces()
        {
            int pieceWidth = groupBoxPuzzle.Width / PUZZLE_SIZE;
            int pieceHeight = groupBoxPuzzle.Height / PUZZLE_SIZE;

            for (int i = 0; i < TOTAL_PIECES; i++)
            {
                if (_puzzlePieces[i] == null)
                {
                    _puzzlePieces[i] = new PictureBoxlar
                    {
                        SizeMode = PictureBoxSizeMode.StretchImage,
                        BorderStyle = BorderStyle.FixedSingle
                    };
                    _puzzlePieces[i].Click += PuzzlePiece_Click;
                }

                _puzzlePieces[i].Width = pieceWidth;
                _puzzlePieces[i].Height = pieceHeight;
                _puzzlePieces[i].Index = i;
                _puzzlePieces[i].Location = new Point(pieceWidth * (i % PUZZLE_SIZE), pieceHeight * (i / PUZZLE_SIZE));

                CreatePieceImage(_sourceImage, _pieceImages, i, pieceWidth, pieceHeight);

                if (!groupBoxPuzzle.Controls.Contains(_puzzlePieces[i]))
                {
                    groupBoxPuzzle.Controls.Add(_puzzlePieces[i]);
                }
            }
        }

        private void CreatePieceImage(Image sourceImage, Image[] pieceImages, int index, int width, int height)
        {
            pieceImages[index] = new Bitmap(width, height);
            using (Graphics graphics = Graphics.FromImage(pieceImages[index]))
            {
                graphics.Clear(Color.White);
                graphics.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
                Rectangle destRect = new Rectangle(0, 0, width, height);
                Rectangle srcRect = new Rectangle(width * (index % PUZZLE_SIZE), 
                    height * (index / PUZZLE_SIZE), width, height);
                graphics.DrawImage(sourceImage, destRect, srcRect, GraphicsUnit.Pixel);
            }
        }

        private void ShufflePieces()
        {
            int[] indices = new int[TOTAL_PIECES];
            for (int i = 0; i < TOTAL_PIECES; i++)
            {
                indices[i] = i;
            }

            _frameIndices = new int[CORRECT_PIECES_REQUIRED];
            
            int correctPiecesCount;
            do
            {
                FisherYatesShuffle(indices);
                correctPiecesCount = CountAndRecordCorrectPieces(indices);
            } while (correctPiecesCount != CORRECT_PIECES_REQUIRED);

            UpdatePieceDisplay(indices);
        }

        private void FisherYatesShuffle(int[] array)
        {
            int n = array.Length;
            while (n > 1)
            {
                n--;
                int k = _random.Next(n + 1);
                int temp = array[n];
                array[n] = array[k];
                array[k] = temp;
            }
        }

        private int CountAndRecordCorrectPieces(int[] indices)
        {
            int correctCount = 0;
            int frameIndex = 0;

            for (int i = 0; i < indices.Length; i++)
            {
                if (i == indices[i])
                {
                    if (frameIndex < CORRECT_PIECES_REQUIRED)
                    {
                        _frameIndices[frameIndex++] = i;
                    }
                    correctCount++;
                }
            }

            return correctCount;
        }

        private void UpdatePieceDisplay(int[] shuffledIndices)
        {
            for (int i = 0; i < TOTAL_PIECES; i++)
            {
                if (_puzzlePieces[i] != null && shuffledIndices[i] < _pieceImages.Length)
                {
                    _puzzlePieces[i].Image = _pieceImages[shuffledIndices[i]];
                    _puzzlePieces[i].ImageIndex = shuffledIndices[i];
                }
            }
        }

        private void HighlightFramePieces()
        {
            if (_frameIndices != null && _frameIndices.Length >= CORRECT_PIECES_REQUIRED)
            {
                for (int i = 0; i < CORRECT_PIECES_REQUIRED; i++)
                {
                    int index = _frameIndices[i];
                    if (index >= 0 && index < TOTAL_PIECES && _puzzlePieces[index] != null)
                    {
                        _puzzlePieces[index].BorderStyle = BorderStyle.Fixed3D;
                    }
                }
            }
        }

        #endregion

        #region Game Logic

        private void SwapPieces(PictureBoxlar piece1, PictureBoxlar piece2)
        {
            if (piece1 == null || piece2 == null || _pieceImages == null)
                return;

            if (IsCorrectMatch(piece1, piece2))
            {
                int tempIndex = piece2.ImageIndex;
                piece2.Image = _pieceImages[piece1.ImageIndex];
                piece2.ImageIndex = piece1.ImageIndex;
                piece1.Image = _pieceImages[tempIndex];
                piece1.ImageIndex = tempIndex;
                UpdateScoreDisplay();
            }
            else
            {
                ApplyScorePenalty();
            }

            if (IsPuzzleComplete())
            {
                ShowGameCompleteMessage();
                SaveScore();
                Application.Exit();
            }
        }

        private bool IsCorrectMatch(PictureBoxlar piece1, PictureBoxlar piece2)
        {
            if (piece1 == null || piece2 == null || piece1.Image == null || _pieceImages == null)
                return false;

            if (piece2.Index < 0 || piece2.Index >= _pieceImages.Length || _pieceImages[piece2.Index] == null)
                return false;

            return CompareImagesFast(piece1.Image, _pieceImages[piece2.Index]);
        }

        private bool CompareImagesFast(Image img1, Image img2)
        {
            using (Bitmap bmp1 = new Bitmap(img1))
            using (Bitmap bmp2 = new Bitmap(img2))
            {
                if (bmp1.Width != bmp2.Width || bmp1.Height != bmp2.Height)
                    return false;

                // LockBits kullanarak daha hızlı karşılaştırma (GetPixel'den çok daha hızlı)
                return CompareBitmapsFast(bmp1, bmp2);
            }
        }

        private bool CompareBitmapsFast(Bitmap bmp1, Bitmap bmp2)
        {
            // Formatlar farklıysa GetPixel kullan (daha yavaş ama güvenli)
            if (bmp1.PixelFormat != bmp2.PixelFormat)
            {
                return CompareBitmapsSafe(bmp1, bmp2);
            }

            System.Drawing.Imaging.BitmapData data1 = null;
            System.Drawing.Imaging.BitmapData data2 = null;

            try
            {
                Rectangle rect = new Rectangle(0, 0, bmp1.Width, bmp1.Height);
                data1 = bmp1.LockBits(rect, System.Drawing.Imaging.ImageLockMode.ReadOnly, bmp1.PixelFormat);
                data2 = bmp2.LockBits(rect, System.Drawing.Imaging.ImageLockMode.ReadOnly, bmp2.PixelFormat);

                int bytesPerPixel = Image.GetPixelFormatSize(bmp1.PixelFormat) / 8;
                int height = bmp1.Height;
                int width = bmp1.Width;
                int byteCount = data1.Stride * height;

                byte[] buffer1 = new byte[byteCount];
                byte[] buffer2 = new byte[byteCount];

                System.Runtime.InteropServices.Marshal.Copy(data1.Scan0, buffer1, 0, byteCount);
                System.Runtime.InteropServices.Marshal.Copy(data2.Scan0, buffer2, 0, byteCount);

                // Pixel bazında karşılaştırma (RGB - 3 byte)
                for (int y = 0; y < height; y++)
                {
                    int rowOffset = y * data1.Stride;
                    for (int x = 0; x < width; x++)
                    {
                        int pixelOffset = rowOffset + (x * bytesPerPixel);
                        
                        // RGB karşılaştırması (Alpha kanalını atla eğer varsa)
                        int pixelSize = bytesPerPixel >= 3 ? 3 : bytesPerPixel;
                        for (int b = 0; b < pixelSize; b++)
                        {
                            if (buffer1[pixelOffset + b] != buffer2[pixelOffset + b])
                            {
                                return false;
                            }
                        }
                    }
                }

                return true;
            }
            catch
            {
                // Hata durumunda güvenli metoda geri dön
                return CompareBitmapsSafe(bmp1, bmp2);
            }
            finally
            {
                if (data1 != null) bmp1.UnlockBits(data1);
                if (data2 != null) bmp2.UnlockBits(data2);
            }
        }

        private bool CompareBitmapsSafe(Bitmap bmp1, Bitmap bmp2)
        {
            if (bmp1.Width != bmp2.Width || bmp1.Height != bmp2.Height)
                return false;

            for (int x = 0; x < bmp1.Width; x++)
            {
                for (int y = 0; y < bmp1.Height; y++)
                {
                    if (bmp1.GetPixel(x, y) != bmp2.GetPixel(x, y))
                        return false;
                }
            }

            return true;
        }

        private bool IsPuzzleComplete()
        {
            if (_puzzlePieces == null || _pieceImages == null)
                return false;

            try
            {
                int totalPixels = 0;
                int matchingPixels = 0;

                for (int i = 0; i < TOTAL_PIECES; i++)
                {
                    if (_puzzlePieces[i] == null || _puzzlePieces[i].Image == null || _pieceImages[i] == null)
                        return false;

                    using (Bitmap currentPiece = new Bitmap(_puzzlePieces[i].Image))
                    using (Bitmap correctPiece = new Bitmap(_pieceImages[i]))
                    {
                        int piecePixelCount = currentPiece.Width * currentPiece.Height;
                        totalPixels += piecePixelCount;

                        if (CompareBitmapsFast(currentPiece, correctPiece))
                        {
                            matchingPixels += piecePixelCount;
                        }
                    }
                }

                return matchingPixels == totalPixels;
            }
            catch
            {
                return false;
            }
        }

        private void ResetSelection()
        {
            _firstSelectedPiece = null;
            _secondSelectedPiece = null;
        }

        private void ResetScore()
        {
            _currentScore = INITIAL_SCORE;
            progress.Visible = true;
            progress.Value = INITIAL_SCORE;
            progress.Maximum = INITIAL_SCORE;
            progress.Minimum = 0;
            label1.Visible = true;
            label1.Text = $"Skorunuz: {INITIAL_SCORE}";
        }

        private void ApplyScorePenalty()
        {
            _currentScore = Math.Max(0, _currentScore - SCORE_PENALTY);
            progress.Value = _currentScore;
            UpdateScoreDisplay();
        }

        private void UpdateScoreDisplay()
        {
            label1.Text = $"Skorunuz: {_currentScore}";
        }

        private void ShowGameCompleteMessage()
        {
            Interaction.MsgBox($"Oyun bitti. Skorunuz: {_currentScore}", 
                MsgBoxStyle.Information, "Tebrikler!");
        }

        #endregion

        #region Score Management

        private void LoadHighScore()
        {
            string scoreFilePath = GetScoreFilePath();

            if (!File.Exists(scoreFilePath))
                return;

            try
            {
                List<ScoreRecord> scores = ReadScoreRecords(scoreFilePath);
                
                if (scores.Count > 0)
                {
                    ScoreRecord highestScore = scores.OrderByDescending(s => s.Score).First();
                    high_score.Text = $"En yüksek skor:\n{highestScore.PlayerName.ToUpper()}:{highestScore.Score}";
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Dosya okuma hatası: {ex.Message}");
            }
        }

        private List<ScoreRecord> ReadScoreRecords(string filePath)
        {
            List<ScoreRecord> scores = new List<ScoreRecord>();

            using (StreamReader reader = new StreamReader(filePath))
            {
                string line;
                while ((line = reader.ReadLine()) != null)
                {
                    if (!string.IsNullOrWhiteSpace(line))
                    {
                        string[] parts = line.Split(',');
                        if (parts.Length >= 2 && int.TryParse(parts[1], out int scoreValue))
                        {
                            scores.Add(new ScoreRecord
                            {
                                PlayerName = parts[0],
                                Score = scoreValue
                            });
                        }
                    }
                }
            }

            return scores;
        }

        private void SaveScore()
        {
            string scoreFilePath = GetScoreFilePath();
            
            try
            {
                using (StreamWriter writer = File.AppendText(scoreFilePath))
                {
                    writer.WriteLine($"{_playerName},{_currentScore}");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Dosya yazma hatası: {ex.Message}");
            }
        }

        private string GetScoreFilePath()
        {
            return Path.Combine(Application.StartupPath, SCORE_FILE_NAME);
        }

        #endregion

        #region Helper Methods

        private void DisposeImage(ref Image image)
        {
            if (image != null)
            {
                image.Dispose();
                image = null;
            }
        }

        #endregion

        #region Nested Classes

        private class ScoreRecord
        {
            public string PlayerName { get; set; }
            public int Score { get; set; }
        }

        #endregion
    }
}

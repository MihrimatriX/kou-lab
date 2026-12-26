@{
  Name = 'OcrFisOkuma'
  Main = 'Tesseract.AnaEkran'
  # fis1.png / fis2.jpg: denemek için örnek fişler
  Data = @('db.properties', 'database', 'tessdata', 'fis1.png', 'fis2.jpg')
  JavaOptions = @('--enable-native-access=ALL-UNNAMED')  # Tesseract (JNA) ve OpenCV yerel kitaplıkları
}

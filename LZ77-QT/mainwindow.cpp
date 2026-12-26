#include "mainwindow.h"
#include "ui_mainwindow.h"
#include "dialoghakkinda.h"
#include "lz77core.h"

#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QMessageBox>
#include <QTextStream>

#include <cstdlib>

MainWindow::MainWindow(QWidget *parent) : QMainWindow(parent), ui(new Ui::MainWindow)
{
    ui->setupUi(this);
}

MainWindow::~MainWindow()
{
    delete ui;
}

void MainWindow::on_lz77_clicked()
{
    const QByteArray utf8 = ui->girdiMetin->toPlainText().toUtf8();
    if (utf8.isEmpty()) {
        QMessageBox::warning(this, tr("Uyarı"), tr("Metin alanı boş."));
        return;
    }

    if (utf8.size() > 256 * 1024 * 1024) {
        QMessageBox::warning(this, tr("Uyarı"), tr("Metin çok büyük (en fazla 256 MB)."));
        return;
    }

    const int metin_boyutu = static_cast<int>(utf8.size());
    int token_sayisi = 0;
    Lz77Token *encoded = lz77_encode(utf8.constData(), metin_boyutu, &token_sayisi);
    if (!encoded) {
        QMessageBox::critical(this, tr("Hata"), tr("Bellek ayırılamadı."));
        return;
    }

    const QString dir = QDir::currentPath();
    const QString encPath = dir + QStringLiteral("/encoded_LZ77.data");
    const QString decPath = dir + QStringLiteral("/decoded_LZ77.data");

    {
        QFile f(encPath);
        if (!f.open(QIODevice::WriteOnly)) {
            free(encoded);
            QMessageBox::warning(this, tr("Uyarı"), tr("Sıkıştırılmış dosya yazılamadı."));
            return;
        }
        f.write(reinterpret_cast<const char *>(encoded),
                static_cast<qint64>(sizeof(Lz77Token) * static_cast<size_t>(token_sayisi)));
    }

    int decode_boyutu = 0;
    char *decoded_buf = lz77_decode(encoded, token_sayisi, &decode_boyutu);
    free(encoded);

    if (!decoded_buf) {
        QMessageBox::critical(this, tr("Hata"), tr("Açma (decode) başarısız."));
        return;
    }

    {
        QFile f(decPath);
        if (!f.open(QIODevice::WriteOnly)) {
            free(decoded_buf);
            QMessageBox::warning(this, tr("Uyarı"), tr("Açılmış dosya yazılamadı."));
            return;
        }
        f.write(decoded_buf, decode_boyutu);
    }
    free(decoded_buf);

    const int lzboyut = static_cast<int>(token_sayisi * static_cast<int>(sizeof(Lz77Token)));
    const double oran = 100.0 * static_cast<double>(lzboyut) / static_cast<double>(metin_boyutu);
    const int barVal = qBound(0, static_cast<int>(100.0 - oran), 100);

    ui->boyut->setText(QString::number(metin_boyutu));
    ui->lzboyut->setText(QString::number(lzboyut));
    ui->barLZ77->setValue(barVal);

    ui->infoPan->setWordWrap(true);
    ui->infoPan->setAlignment(Qt::AlignTop | Qt::AlignLeft);
    ui->infoPan->setText(
        tr("Orijinal: %1 bayt\n"
           "Token çıktısı: %2 bayt (%3 token)\n"
           "Decode doğrulama: %4 bayt\n"
           "Dosyalar:\n%5\n%6")
            .arg(metin_boyutu)
            .arg(lzboyut)
            .arg(token_sayisi)
            .arg(decode_boyutu)
            .arg(encPath)
            .arg(decPath));

    QMessageBox::information(this, tr("Tamam"), tr("Sıkıştırma tamamlandı."));
}

void MainWindow::on_dosyaSec_clicked()
{
    const QString filename = QFileDialog::getOpenFileName(
        this, tr("Dosya seç"), QString(),
        tr("Metin dosyası (*.txt);;Tüm dosyalar (*.*)"));
    if (filename.isEmpty())
        return;

    QFile file(filename);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QMessageBox::warning(this, tr("Uyarı"), tr("Dosya açılamadı."));
        return;
    }

    QTextStream in(&file);
    ui->girdiMetin->setPlainText(in.readAll());
}

void MainWindow::on_pushButton_clicked()
{
    DialogHakkinda dialog(this);
    dialog.setModal(true);
    dialog.setFixedSize(400, 250);
    dialog.exec();
}

-- Uygulama artik SQLite kullanir ve ayni tablolari ilk acilista kendisi olusturur
-- (YazLab23\Models\YazLab23Entities3.cs). Bu dosya SQL Server karsiligi olarak durur;
-- buradaki demo sifresi duz metindir, uygulama ise PBKDF2 ozeti bekler.
-- Yerel SQL Server / LocalDB icin YazLab23 tablolari.
-- Calistirma (ornek): sqlcmd -S "(localdb)\MSSQLLocalDB" -i Schema.sql

IF DB_ID(N'YazLab23Db') IS NULL
BEGIN
    CREATE DATABASE [YazLab23Db];
END
GO

USE [YazLab23Db];
GO

IF OBJECT_ID(N'dbo.Kullanici', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Kullanici] (
        [KullaniciID] INT IDENTITY(1,1) NOT NULL,
        [KullaniciAdi] NVARCHAR(50) NOT NULL,
        [Kullanicisifre] NVARCHAR(50) NULL,
        CONSTRAINT [PK_Kullanici] PRIMARY KEY CLUSTERED ([KullaniciAdi] ASC)
    );
END
GO

IF OBJECT_ID(N'dbo.Kampanya', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Kampanya] (
        [FirmaID] INT IDENTITY(1,1) NOT NULL,
        [FirmaAdi] NVARCHAR(50) NULL,
        [FirmaLokasyonX] INT NOT NULL,
        [FirmaLokasyonY] INT NOT NULL,
        [KampanyaIcerik] NVARCHAR(50) NULL,
        [KampanyaSuresi] INT NOT NULL,
        [KampanyaTarih] NVARCHAR(50) NULL,
        [Tur] NVARCHAR(50) NULL,
        CONSTRAINT [PK_Kampanya] PRIMARY KEY CLUSTERED ([FirmaID] ASC)
    );
END
GO

-- Ornek veri (yoksa ekle)
IF NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciAdi = N'demo')
    INSERT INTO dbo.Kullanici (KullaniciAdi, Kullanicisifre) VALUES (N'demo', N'demo123');

IF NOT EXISTS (SELECT 1 FROM dbo.Kampanya)
BEGIN
    INSERT INTO dbo.Kampanya (FirmaAdi, FirmaLokasyonX, FirmaLokasyonY, KampanyaIcerik, KampanyaSuresi, KampanyaTarih, Tur)
    VALUES
    (N'Ornek Firma', 41, 29, N'Yaz kampanyasi', 30, N'2026-01-01', N'Giyim'),
    (N'Ikinci Firma', 39, 35, N'Kis indirimi', 14, N'2026-02-01', N'Elektronik');
END
GO

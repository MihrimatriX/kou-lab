<?php 
	include 'dbConfig.php';
	OturumBaslat(); // session kullanımı başlattık

	if(!isset($_SESSION['kullaniciAdi'])) { 
		http_response_code(403);
		die("Öncelikle giriş yapmanız gereklidi!");
	}

//Backend Kodu

	$turler = ['Gundem', 'Spor', 'Egitim', 'Ekonomi'];
	$msg = '';
	$resim = $baslik = $tarih = $tur = $icerik = '';

	if($_SERVER['REQUEST_METHOD'] === 'POST')
	{
		//Gelen verileri değişkenlere atiyoruz
		$resim = trim(PostAlani('Resim'));
		$baslik = trim(PostAlani('Baslik'));
		$tarih = PostAlani('Tarih');
		$tur = PostAlani('Tur');
		$icerik = trim(PostAlani('Icerik'));
		$gun = DateTime::createFromFormat('!Y-m-d', $tarih);

		if(!CsrfGecerli()) {
			$msg = 'Oturum süresi doldu, lütfen tekrar deneyin';
		} else if(isset($_POST['cikis'])) {
			$_SESSION = [];
			session_destroy();
			header('Location: giris.php');
			exit;
		} else if($resim === '' || $baslik === '' || $tarih === '' || $tur === '' || $icerik === '') { //Verilerin boş olup olmadığı kontrolü
			$msg = 'Lütfen boş bırakmayın';
		} else if(!preg_match('#^https?://[^\s"\'<>]+$#iu', $resim)) {
			$msg = 'Resim, http:// veya https:// ile başlayan bir adres olmalı';
		} else if(!in_array($tur, $turler, true) || !$gun || $gun->format('Y-m-d') !== $tarih) {
			$msg = 'Haber türü veya tarih geçersiz';
		} else {
			$connect = OpenCon();
			try {
				$sorgu = $connect->prepare('INSERT INTO haber (Resim, Baslik, Icerik, Tur, Tarih, Begenme, Begenmeme, Goruntulenme, ButonKontrol, BildirimKontrol) VALUES (?, ?, ?, ?, ?, 0, 0, 0, 0, 0)'); //Veritabanına ekliyoruz
				$sorgu->bind_param('sssss', $resim, $baslik, $icerik, $tur, $tarih);
				$sorgu->execute();
				$msg = 'Haber Eklendi!';
				$resim = $baslik = $tarih = $tur = $icerik = '';
			} catch (mysqli_sql_exception $e) {
				error_log('Haber eklenemedi: ' . $e->getMessage());
				$msg = 'Haber Eklenemedi!';
			}
			CloseCon($connect);
		}
	}

 ?>

<!DOCTYPE html>
<html lang="tr">
<head><meta charset="utf-8"><title>Haber Ekle</title></head>
<body background="images/admin.jpg">
<form action="admin.php" method="POST" accept-charset="UTF-8">
<input type="hidden" name="csrf" value="<?php echo Temiz(CsrfAnahtari()); ?>"/>
<table>

		<tr>
			<td>Resim</td>
			<td>:</td>
			<td> <input type="text" name="Resim" maxlength="1024" value="<?php echo Temiz($resim); ?>" style="width: 200px;"/></td>
		</tr>

		<tr>
			<td>Başlık</td>
			<td>:</td>
			<td> <input type="text" name="Baslik" maxlength="1024" value="<?php echo Temiz($baslik); ?>" style="width: 200px;"/></td>
		</tr>

		<tr>
			<td>Yayınlanma Tarihi</td>
			<td>:</td>
			<td><input type="date" name="Tarih" min="2018-12-12" max="<?php echo date('Y-m-d', strtotime('+1 year')); ?>" value="<?php echo Temiz($tarih); ?>" style="width: 200px;"/></td>
		</tr>

		<tr>
			<td>Haber Türü</td>
			<td>:</td>
		<td><select  style="width: 205px;" name="Tur">
		<?php foreach($turler as $t) { ?>
		  <option value="<?php echo $t; ?>"<?php if($t === $tur) echo ' selected'; ?>><?php echo $t; ?></option>
		<?php } ?>
		</select></td>

		</tr>
		<tr>
			<td>İçerik</td>
			<td>:</td>
			<td> <textarea name="Icerik" id="" cols="185" rows="20"><?php echo "\n" . Temiz($icerik); ?></textarea> </td>
		</tr>
		<tr>
			<td colspan="3" style="text-align:right;"> <button type="submit" name="gonder"> Gönder</button> <button type="submit" name="cikis"> Çıkış</button></td>
		</tr>
		
	</table>

</form>
<?php echo Temiz($msg); ?>
</body>
</html>

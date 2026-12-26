<?php
	// Admin parolasını değiştirir (yalnızca komut satırından):
	//   php parola-ayarla.php admin
	if (PHP_SAPI !== 'cli') {
		http_response_code(404);
		exit;
	}
	include 'dbConfig.php';
	ini_set('display_errors', '1');

	$kullaniciAdi = $argv[1] ?? 'admin';
	echo "$kullaniciAdi için yeni parola: ";
	$parola = rtrim((string) fgets(STDIN), "\r\n");
	if (strlen($parola) < 8) {
		exit("Parola en az 8 karakter olmalı.\n");
	}

	$ozet = password_hash($parola, PASSWORD_DEFAULT);
	$connect = OpenCon();
	$sorgu = $connect->prepare('UPDATE admin SET parola = ? WHERE kullaniciAdi = ?');
	$sorgu->bind_param('ss', $ozet, $kullaniciAdi);
	$sorgu->execute();
	echo $sorgu->affected_rows > 0 ? "Parola değiştirildi.\n" : "Kullanıcı bulunamadı: $kullaniciAdi\n";
	CloseCon($connect);

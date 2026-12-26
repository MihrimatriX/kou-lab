<?php 

	// Hata ayrıntıları tarayıcıya değil sunucu günlüğüne yazılır
	ini_set('display_errors', '0');
	ini_set('log_errors', '1');
	set_exception_handler(function ($e) {
		error_log((string) $e);
		http_response_code(500);
		echo 'Beklenmeyen bir hata oluştu. Ayrıntı sunucu günlüğünde.';
	});

	// Ortam değişkeni tanımlıysa onu, değilse varsayılanı verir
	function Ayar($ad, $varsayilan)
	{
		$deger = getenv($ad);
		return $deger === false ? $varsayilan : $deger;
	}

	function OpenCon()
 	{
	  	//Veritabani bilgileri
		$servername = Ayar('DB_HOST', '127.0.0.1');
		$port = (int) Ayar('DB_PORT', '3306');
		$username = Ayar('DB_USER', 'kou');
		$password = Ayar('DB_PASSWORD', 'kou_lab');
		$dbname = Ayar('DB_NAME', 'admin paneli');

		mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
		try {
			$connect = mysqli_init();
			$connect->options(MYSQLI_OPT_CONNECT_TIMEOUT, 5);
			$connect->options(MYSQLI_OPT_INT_AND_FLOAT_NATIVE, 1); // sayılar JSON'da metin değil sayı olarak gider
			$connect->real_connect($servername, $username, $password, $dbname, $port);	// Baglanti oluşturulur
			$connect->set_charset('utf8mb4');
		} catch (mysqli_sql_exception $e) {
			error_log('Veritabanı bağlantısı kurulamadı: ' . $e->getMessage());
			http_response_code(503);
			die('Veritabanına bağlanılamadı. MySQL çalışıyor mu, DB_HOST / DB_USER / DB_PASSWORD doğru mu?');
		}

	return $connect;
	}
	
	function CloseCon($connect)
	{
		$connect -> close();
	}

	// Oturumu güvenli çerez ayarlarıyla başlatır, sayfa güvenlik başlıklarını gönderir
	function OturumBaslat()
	{
		ini_set('session.use_strict_mode', '1');
		session_set_cookie_params([
			'path' => '/',
			'httponly' => true,
			'samesite' => 'Strict',
			'secure' => !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off',
		]);
		session_start();

		header('Content-Type: text/html; charset=UTF-8');
		header('X-Content-Type-Options: nosniff');
		header('X-Frame-Options: DENY');
		header('Referrer-Policy: same-origin');
		header("Content-Security-Policy: default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; form-action 'self'; frame-ancestors 'none'; base-uri 'none'");
	}

	// Formun bu siteden gönderildiğini doğrulayan anahtar (CSRF)
	function CsrfAnahtari()
	{
		if (empty($_SESSION['csrf'])) {
			$_SESSION['csrf'] = bin2hex(random_bytes(32));
		}
		return $_SESSION['csrf'];
	}

	function CsrfGecerli()
	{
		return isset($_POST['csrf']) && is_string($_POST['csrf']) && hash_equals(CsrfAnahtari(), $_POST['csrf']);
	}

	// Metni HTML içinde güvenle yazdırmak için
	function Temiz($metin)
	{
		return htmlspecialchars((string) $metin, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
	}

	// POST alanını metin olarak verir; yoksa ya da dizi gönderilmişse boş döner
	function PostAlani($ad)
	{
		return isset($_POST[$ad]) && is_string($_POST[$ad]) ? $_POST[$ad] : '';
	}

 ?>
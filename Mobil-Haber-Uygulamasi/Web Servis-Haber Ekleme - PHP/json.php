<?php  

	include 'dbConfig.php';
	$connect = OpenCon();
	header('Content-Type: application/json; charset=UTF-8');
	header('X-Content-Type-Options: nosniff');

	// Sayaçları değiştiren istekler yalnızca POST ile yapılır; bağlantı önizlemesi ya da
	// arama motoru gibi GET istekleri beğeni/görüntülenme eklemesin
	function PostZorunlu()
	{
		if($_SERVER['REQUEST_METHOD'] !== 'POST') {
			http_response_code(405);
			header('Allow: POST');
			die('{"hata": "Bu istek POST ile yapılmalıdır"}');
		}
	}

	// Verilen sayaç sorgusunu istekteki id ile çalıştırır
	function SayacArtir($connect, $sql)
	{
		PostZorunlu();
		$id = filter_var($_GET['id'], FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
		if($id === false) {
			http_response_code(400);
			die('{"hata": "Geçersiz id"}');
		}
		$sorgu = $connect->prepare($sql);
		$sorgu->bind_param('i', $id);
		$sorgu->execute();
	}

	// Eger gelen index parametresinin degeri 1 ise json verileri isteniyor
	if(isset($_GET['json']))
	{
		$sql="SELECT * FROM haber"; //Tüm haberlerin dönmesi için gerekli sql kodu
		$result = mysqli_query($connect, $sql);
		$json_array = array();//Json verilerinin barınacağı dizi

		while ( $satir = mysqli_fetch_assoc($result))  { //Her satiri diziye atiyoruz
			$json_array[] = $satir;
		  }

		echo json_encode($json_array, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE); //Verileri Json ile encode ediyoruz
	}

	else if(isset($_GET['view']) && isset($_GET['id']))
	{
		SayacArtir($connect, 'UPDATE haber SET Goruntulenme = Goruntulenme + 1 WHERE id = ?');
	}

	else if(isset($_GET['like']) && isset($_GET['id']))
	{
		SayacArtir($connect, 'UPDATE haber SET Begenme = Begenme + 1, ButonKontrol = 1 WHERE id = ?');
	}

	else if(isset($_GET['dislike']) && isset($_GET['id']))
	{
		SayacArtir($connect, 'UPDATE haber SET Begenmeme = Begenmeme + 1, ButonKontrol = 1 WHERE id = ?');
	}

	else if(isset($_GET['notification']))
	{	
		PostZorunlu();
		//Bildirimi gönderilmemiş son haberi "gönderildi" yapar; böyle bir haber yoksa bildirim olmaz
		mysqli_query($connect, 'UPDATE haber SET BildirimKontrol = 1 WHERE BildirimKontrol = 0 ORDER BY id DESC LIMIT 1');
		echo json_encode(['bildirim' => mysqli_affected_rows($connect) > 0 ? 'true' : 'false']);
	}


	CloseCon($connect);

?>

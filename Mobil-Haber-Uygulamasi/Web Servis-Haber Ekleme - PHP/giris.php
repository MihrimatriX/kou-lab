<?php
   include 'dbConfig.php'; //Veritabani baglanti islemleri
   OturumBaslat();

   $msg = '';
   $kullaniciAdi = PostAlani('username');
   $parola = PostAlani('password');

   if (isset($_POST['login']) && $kullaniciAdi !== '' && $parola !== '') { // Post isteklerini yakalar
      if (!CsrfGecerli()) {
         $msg = 'Oturum süresi doldu, lütfen tekrar deneyin';
      } else {
         $connect = OpenCon();
         $sorgu = $connect->prepare('SELECT kullaniciAdi, parola FROM admin WHERE kullaniciAdi = ?'); //Girilen kullaniciyi veritabaninda arar
         $sorgu->bind_param('s', $kullaniciAdi);
         $sorgu->execute();
         $kayit = $sorgu->get_result()->fetch_assoc();
         CloseCon($connect);

         // Kullanıcı yoksa da aynı süre harcanır; yanıt süresinden kullanıcı adı anlaşılmaz
         $ozet = $kayit['parola'] ?? '$2y$12$deJYKzoU39ALCt.R5hn2SeLcdahEGgQ7WmkTmEx1ZFJ23fjA0llve';
         if (password_verify($parola, $ozet) && $kayit) // Parola dogruysa giris yapilir
         {
            session_regenerate_id(true);
            $_SESSION = ['kullaniciAdi' => $kayit['kullaniciAdi']];
            $msg = 'Giriş Yapıldı';
            header('Refresh: 1; URL=admin.php'); //Haberlerin eklenecegi bolume yonlendirme yapilir
         } else {
            $msg = 'Yanlış Kullanıcı Adı veya Parola';
         }
      }
   }
?>
<!DOCTYPE html>
<html lang = "tr">
   
   <head>
      <meta charset = "utf-8">
      <title>Giriş</title>
      <link href = "css/bootstrap.min.css" rel = "stylesheet">
      
      <style>
         body {
            padding-top: 40px;
            padding-bottom: 40px;
            background-color: #ADABAB;
            font-family: "Helvetica Neue", Helvetica, Arial, sans-serif;
            font-size: 14px;
         }

         .btn-primary {
            --bs-btn-bg: #337ab7;
            --bs-btn-border-color: #2e6da4;
            --bs-btn-hover-bg: #286090;
            --bs-btn-hover-border-color: #204d74;
            --bs-btn-active-bg: #286090;
            --bs-btn-active-border-color: #204d74;
            --bs-btn-font-size: 18px;
         }

         h4 {
            font-size: 18px;
         }
         
         .form-signin {
            max-width: 330px;
            padding: 15px;
            margin: 0 auto;
            color: #017572;
         }
         
         .form-signin .form-signin-heading,
         .form-signin .checkbox {
            margin-bottom: 10px;
         }
         
         .form-signin .checkbox {
            font-weight: normal;
         }
         
         .form-signin .form-control {
            position: relative;
            height: auto;
            -webkit-box-sizing: border-box;
            -moz-box-sizing: border-box;
            box-sizing: border-box;
            padding: 10px;
            font-size: 16px;
         }
         
         .form-signin .form-control:focus {
            z-index: 2;
         }
         
         .form-signin input[type="email"] {
            margin-bottom: -1px;
            border-bottom-right-radius: 0;
            border-bottom-left-radius: 0;
            border-color:#017572;
         }
         
         .form-signin input[type="password"] {
            margin-bottom: 10px;
            border-top-left-radius: 0;
            border-top-right-radius: 0;
            border-color:#017572;
         }
         
         h2{
            font-size: 30px;
            text-align: center;
            color: #017572;
         }
      </style>
      
   </head>
	
   <body>
      
      <h2>Kullanıcı Adı ve Parolanızı Giriniz</h2> 
      <div class = "container">
      
         <form class = "form-signin" role = "form" 
            action = "giris.php" method = "POST">
            <input type = "hidden" name = "csrf" value = "<?php echo Temiz(CsrfAnahtari()); ?>">
            <h4 class = "form-signin-heading"><?php echo Temiz($msg); ?></h4>
            <input type = "text" class = "form-control" 
               name = "username" placeholder = "kullanici adi" 
               required autofocus><br>
            <input type = "password" class = "form-control"
               name = "password" placeholder = "parola" required>
            <button class = "btn btn-lg btn-primary w-100" type = "submit" 
               name = "login">Giriş</button>
         </form>
			
         
      </div> 
      
   </body>
</html>
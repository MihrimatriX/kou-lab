package com.yavuzozguven.yazlab23;

import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.RelativeLayout;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class LoginActivity extends AppCompatActivity {

    private final ExecutorService arkaPlan = Executors.newSingleThreadExecutor();
    private final Handler arayuz = new Handler(Looper.getMainLooper());
    EditText gelenAd;
    EditText gelenSifre;
    RelativeLayout rl;
    RelativeLayout rl2;
    EditText eksen_x;
    EditText eksen_y;
    EditText esik;
    Button konumal;

    private String apiBase() {
        return getString(R.string.api_base_url).replaceAll("/+$", "");
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_login);
        Button login = (Button) findViewById(R.id.login);
        Button kaydol = (Button) findViewById(R.id.kaydol);
        gelenAd = (EditText) findViewById(R.id.gelenAd);
        gelenSifre = (EditText) findViewById(R.id.gelenSifre);
        rl = (RelativeLayout) findViewById(R.id.son_lay);
        rl2 = (RelativeLayout) findViewById(R.id.ilk_lay);
        eksen_x = (EditText) findViewById(R.id.eksen_x);
        eksen_y = (EditText) findViewById(R.id.eksen_y);
        esik = (EditText) findViewById(R.id.esik_deger);
        konumal = (Button) findViewById(R.id.konum_al);

        rl.setVisibility(View.INVISIBLE);

        login.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                String ad = gelenAd.getText().toString().trim();
                String sifre = gelenSifre.getText().toString().trim();
                girisYap(ad, sifre);
            }
        });

        kaydol.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                String ad = gelenAd.getText().toString().trim();
                String sifre = gelenSifre.getText().toString().trim();
                kaydol(ad, sifre);
            }
        });
    }

    @Override
    protected void onDestroy() {
        arkaPlan.shutdown();
        super.onDestroy();
    }

    /**
     * Giris: ad ve sifre sunucuda dogrulanir; kullanici listesi telefona indirilmez.
     */
    private void girisYap(final String ad, final String sifre) {
        if (ad.isEmpty() || sifre.isEmpty()) {
            Toast.makeText(this, "Kullanici adi ve sifre gerekli", Toast.LENGTH_SHORT).show();
            return;
        }
        final String url = apiBase() + "/api/Kullanici/giris";
        arkaPlan.execute(new Runnable() {
            @Override
            public void run() {
                final int kod = new HttpHandler().postKullaniciJson(url, ad, sifre);
                arayuz.post(new Runnable() {
                    @Override
                    public void run() {
                        girisSonucu(kod);
                    }
                });
            }
        });
    }

    private void girisSonucu(int kod) {
        if (isFinishing() || isDestroyed()) {
            return;
        }
        if (kod >= 200 && kod < 300) {
            rl.setVisibility(View.VISIBLE);
            rl2.setVisibility(View.INVISIBLE);
            konumal.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    Intent intent = new Intent(getBaseContext(), MapsActivity.class);
                    intent.putExtra("x_eksen", eksen_x.getText().toString());
                    intent.putExtra("y_eksen", eksen_y.getText().toString());
                    intent.putExtra("esik", esik.getText().toString());
                    startActivity(intent);
                }
            });
        } else if (kod == 400 || kod == 401) {
            Toast.makeText(getApplicationContext(), "Basarisiz Giris", Toast.LENGTH_SHORT).show();
        } else if (kod == 429) {
            cokDenemeUyarisi();
        } else if (kod > 0) {
            Toast.makeText(getApplicationContext(), "Sunucu hatasi (HTTP " + kod + ")", Toast.LENGTH_LONG).show();
        } else {
            Toast.makeText(getApplicationContext(),
                    "Sunucuya baglanilamadi. API calisiyor mu? (api_base_url)",
                    Toast.LENGTH_LONG).show();
        }
    }

    /** Sunucu ayni adresten dakikada 10 giris/kayit denemesine izin verir. */
    private void cokDenemeUyarisi() {
        Toast.makeText(getApplicationContext(),
                "Cok fazla deneme yapildi. Bir dakika sonra tekrar deneyin.", Toast.LENGTH_LONG).show();
    }

    /**
     * Kayit: JSON POST; kullanici adi alinmissa sunucu 409 doner.
     */
    private void kaydol(final String ad, final String sifre) {
        if (ad.isEmpty() || sifre.isEmpty()) {
            Toast.makeText(this, "Kullanici adi ve sifre gerekli", Toast.LENGTH_SHORT).show();
            return;
        }
        final String url = apiBase() + "/api/Kullanici";
        arkaPlan.execute(new Runnable() {
            @Override
            public void run() {
                final int kod = new HttpHandler().postKullaniciJson(url, ad, sifre);
                arayuz.post(new Runnable() {
                    @Override
                    public void run() {
                        kayitSonucu(kod);
                    }
                });
            }
        });
    }

    private void kayitSonucu(int kod) {
        if (isFinishing() || isDestroyed()) {
            return;
        }
        if (kod == 409) {
            Toast.makeText(LoginActivity.this, "Bu kullanici adi zaten var", Toast.LENGTH_SHORT).show();
        } else if (kod >= 200 && kod < 300) {
            Toast.makeText(LoginActivity.this, "Basariyla kaydolundu", Toast.LENGTH_SHORT).show();
        } else if (kod == 429) {
            cokDenemeUyarisi();
        } else {
            Toast.makeText(LoginActivity.this, "Kayit basarisiz (API / ag kontrol)", Toast.LENGTH_LONG).show();
        }
    }
}

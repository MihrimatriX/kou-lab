package com.yavuzozguven.yazlab23;

import android.content.Intent;
import android.os.AsyncTask;
import android.support.v7.app.AppCompatActivity;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.RelativeLayout;
import android.widget.Toast;

import java.util.ArrayList;

public class LoginActivity extends AppCompatActivity {

    ArrayList<Kullanicilar> kullanicilar = new ArrayList<Kullanicilar>();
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
                new getUsers(apiBase()).execute();
            }
        });

        kaydol.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                String ad = gelenAd.getText().toString().trim();
                String sifre = gelenSifre.getText().toString().trim();
                new postUsers(apiBase(), ad, sifre).execute();
            }
        });
    }

    class getUsers extends AsyncTask<Void, Void, Void> {
        private final String apiBase;

        getUsers(String apiBase) {
            this.apiBase = apiBase;
        }

        @Override
        protected Void doInBackground(Void... voids) {
            HttpHandler httpHandler = new HttpHandler();
            kullanicilar = httpHandler.makeServiceCallKullanici(apiBase + "/api/Kullanici");
            return null;
        }

        @Override
        protected void onPostExecute(Void aVoid) {
            String ad = gelenAd.getText().toString().trim();
            String sifre = gelenSifre.getText().toString().trim();
            int cntrl = 0;
            for (int i = 0; i < kullanicilar.size(); i++) {
                if (kullanicilar.get(i).getKullaniciAd().equals(ad)) {
                    if (kullanicilar.get(i).getKullaniciSifre().equals(sifre)) {
                        cntrl = 1;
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
                    }
                }
            }
            if (cntrl == 0) {
                if (kullanicilar.isEmpty()) {
                    Toast.makeText(getApplicationContext(),
                            "Sunucuya baglanilamadi. API calisiyor mu? (api_base_url / IIS Express)",
                            Toast.LENGTH_LONG).show();
                } else {
                    Toast.makeText(getApplicationContext(), "Basarisiz Giris", Toast.LENGTH_SHORT).show();
                }
            }
            super.onPostExecute(aVoid);
        }
    }

    /**
     * Kayit: once kullanici listesi cekilir, JSON POST ile Web API'ye uyumlu kayit.
     */
    class postUsers extends AsyncTask<Void, Void, String> {
        private final String apiBase;
        private final String ad;
        private final String sifre;

        postUsers(String apiBase, String ad, String sifre) {
            this.apiBase = apiBase;
            this.ad = ad;
            this.sifre = sifre;
        }

        @Override
        protected String doInBackground(Void... voids) {
            if (ad.isEmpty() || sifre.isEmpty()) {
                return "empty";
            }
            HttpHandler h = new HttpHandler();
            String url = apiBase + "/api/Kullanici";
            ArrayList<Kullanicilar> list = h.makeServiceCallKullanici(url);
            for (int i = 0; i < list.size(); i++) {
                if (list.get(i).getKullaniciAd().equals(ad)) {
                    return "exists";
                }
            }
            if (h.postKullaniciJson(url, ad, sifre)) {
                return "ok";
            }
            return "fail";
        }

        @Override
        protected void onPostExecute(String result) {
            if ("empty".equals(result)) {
                Toast.makeText(LoginActivity.this, "Kullanici adi ve sifre gerekli", Toast.LENGTH_SHORT).show();
            } else if ("exists".equals(result)) {
                Toast.makeText(LoginActivity.this, "Bu kullanici adi zaten var", Toast.LENGTH_SHORT).show();
            } else if ("ok".equals(result)) {
                Toast.makeText(LoginActivity.this, "Basariyla kaydolundu", Toast.LENGTH_SHORT).show();
            } else {
                Toast.makeText(LoginActivity.this, "Kayit basarisiz (API / ag kontrol)", Toast.LENGTH_LONG).show();
            }
        }
    }
}

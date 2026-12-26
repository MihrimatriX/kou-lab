package com.yavuzozguven.yazlab23;

import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.Charset;
import java.util.ArrayList;

/**
 * HTTP ve HTTPS GET/POST; Windows yerel sunucu (http://) ve UTF-8 destekler.
 */
public class HttpHandler {

    private static final String TAG = "HttpHandler";
    private static final Charset UTF8 = Charset.forName("UTF-8");

    private static InputStream openGetStream(String requestURL) throws Exception {
        URL url = new URL(requestURL);
        HttpURLConnection connection = (HttpURLConnection) url.openConnection();
        connection.setRequestMethod("GET");
        connection.setConnectTimeout(15000);
        connection.setReadTimeout(20000);
        return connection.getInputStream();
    }

    public ArrayList<Kampanyalar> MakeServiceCallKampanya(String requestURL) {
        ArrayList<Kampanyalar> kampanyalar = new ArrayList<Kampanyalar>();
        try {
            InputStream is = openGetStream(requestURL);
            String response = convertStreamToString(is);
            JSONArray ja = new JSONArray(response);
            for (int i = 0; i < ja.length(); i++) {
                JSONObject jo = ja.getJSONObject(i);
                Kampanyalar kampanya = new Kampanyalar();
                kampanya.setFirmaAdi("" + jo.get("FirmaAdi"));
                kampanya.setFirmaicerik("" + jo.get("KampanyaIcerik"));
                kampanya.setTarih("" + jo.get("KampanyaTarih"));
                kampanya.setTur("" + jo.get("Tur"));
                kampanya.setFirmaX(Integer.parseInt("" + jo.get("FirmaLokasyonX")));
                kampanya.setFirmaY(Integer.parseInt("" + jo.get("FirmaLokasyonY")));
                kampanya.setSure(Integer.parseInt("" + jo.get("KampanyaSuresi")));
                kampanyalar.add(kampanya);
            }
        } catch (Exception e) {
            Log.e(TAG, "MakeServiceCallKampanya: " + requestURL, e);
        }
        return kampanyalar;
    }

    /**
     * Web API'ye JSON govde (KullaniciAdi, Kullanicisifre) ile POST gonderir.
     * Kayit: api/Kullanici, giris: api/Kullanici/giris.
     *
     * @return HTTP durum kodu; sunucuya ulasilamadiysa -1
     */
    public int postKullaniciJson(String requestURL, String kullaniciAdi, String sifre) {
        HttpURLConnection connection = null;
        try {
            URL url = new URL(requestURL);
            connection = (HttpURLConnection) url.openConnection();
            connection.setRequestMethod("POST");
            connection.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
            connection.setConnectTimeout(15000);
            connection.setReadTimeout(20000);
            connection.setDoOutput(true);

            JSONObject body = new JSONObject();
            body.put("KullaniciAdi", kullaniciAdi);
            body.put("Kullanicisifre", sifre);
            byte[] bytes = body.toString().getBytes(UTF8);
            OutputStream os = connection.getOutputStream();
            os.write(bytes);
            os.flush();
            os.close();

            return connection.getResponseCode();
        } catch (Exception e) {
            Log.e(TAG, "postKullaniciJson: " + requestURL, e);
            return -1;
        } finally {
            if (connection != null) {
                connection.disconnect();
            }
        }
    }

    private String convertStreamToString(InputStream is) {
        StringBuilder sb = new StringBuilder();
        try {
            BufferedReader br = new BufferedReader(new InputStreamReader(is, UTF8));
            String line;
            while ((line = br.readLine()) != null) {
                sb.append(line).append('\n');
            }
        } catch (Exception e) {
            Log.e(TAG, "convertStreamToString", e);
        } finally {
            try {
                is.close();
            } catch (Exception ignored) {
            }
        }
        return sb.toString();
    }
}

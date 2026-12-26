package com.yavuzozguven.yazlab23;

import android.Manifest;
import android.content.Context;
import android.content.pm.PackageManager;
import android.location.Criteria;
import android.location.Location;
import android.location.LocationManager;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.Menu;
import android.view.MenuInflater;
import android.view.MenuItem;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;

import com.google.android.gms.maps.CameraUpdateFactory;
import com.google.android.gms.maps.GoogleMap;
import com.google.android.gms.maps.OnMapReadyCallback;
import com.google.android.gms.maps.SupportMapFragment;
import com.google.android.gms.maps.UiSettings;
import com.google.android.gms.maps.model.BitmapDescriptorFactory;
import com.google.android.gms.maps.model.LatLng;
import com.google.android.gms.maps.model.MarkerOptions;

import java.util.ArrayList;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class MapsActivity extends AppCompatActivity implements OnMapReadyCallback {

    static final LatLng ist = new LatLng(41.10, 29.01);
    LocationManager locationManager;
    String provider;
    Location location;
    static int Rm = 3961;
    static int Rk = 6373;
    ArrayList<Kampanyalar> kampanyalar = new ArrayList<Kampanyalar>();
    private GoogleMap mMap;
    private String apiBase;
    private static final int KONUM_IZNI = 1;
    private final ExecutorService arkaPlan = Executors.newSingleThreadExecutor();
    private final Handler arayuz = new Handler(Looper.getMainLooper());

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        apiBase = getString(R.string.api_base_url).replaceAll("/+$", "");
        setContentView(R.layout.activity_maps);
        SupportMapFragment mapFragment = (SupportMapFragment) getSupportFragmentManager()
                .findFragmentById(R.id.map);
        mapFragment.getMapAsync(this);

        locationManager = (LocationManager) getSystemService(Context.LOCATION_SERVICE);
        kampanyalariGetir();
        if (konumIzniVar()) {
            konumuAl();
        } else {
            ActivityCompat.requestPermissions(this,
                    new String[]{Manifest.permission.ACCESS_FINE_LOCATION,
                            Manifest.permission.ACCESS_COARSE_LOCATION}, KONUM_IZNI);
        }
    }

    private boolean konumIzniVar() {
        return ActivityCompat.checkSelfPermission(this,
                Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
                || ActivityCompat.checkSelfPermission(this,
                        Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED;
    }

    private void konumuAl() {
        try {
            Criteria criteria = new Criteria();
            provider = locationManager.getBestProvider(criteria, false);
            if (provider != null) {
                location = locationManager.getLastKnownLocation(provider);
            }
        } catch (SecurityException e) {
            location = null; // yalnizca yaklasik konum izni verilmis olabilir
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions,
                                           @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == KONUM_IZNI && konumIzniVar()) {
            konumuAl();
            konumKatmaniniAc();
        }
    }

    private void konumKatmaniniAc() {
        if (mMap == null || !konumIzniVar()) {
            return;
        }
        try {
            mMap.setMyLocationEnabled(true);
            mMap.getUiSettings().setMyLocationButtonEnabled(true);
        } catch (SecurityException ignored) {
            // izin bu arada geri alinmis
        }
    }

    @Override
    public void onMapReady(@NonNull GoogleMap googleMap) {
        mMap = googleMap;
        konumKatmaniniAc();
        UiSettings uis = googleMap.getUiSettings();
        uis.setCompassEnabled(true);
        uis.setZoomControlsEnabled(true);
        mMap.moveCamera(CameraUpdateFactory.newLatLngZoom(ist, 4));
    }

    private void kampanyalariGetir() {
        final String url = apiBase + "/api/Kampanya";
        arkaPlan.execute(new Runnable() {
            @Override
            public void run() {
                final ArrayList<Kampanyalar> gelen = new HttpHandler().MakeServiceCallKampanya(url);
                arayuz.post(new Runnable() {
                    @Override
                    public void run() {
                        kampanyalar = gelen;
                    }
                });
            }
        });
    }

    @Override
    protected void onDestroy() {
        arkaPlan.shutdown();
        super.onDestroy();
    }

    public boolean onCreateOptionsMenu(Menu menu) {
        MenuInflater inflater = getMenuInflater();
        inflater.inflate(R.menu.map_options, menu);
        return true;
    }

    @Override
    public boolean onOptionsItemSelected(MenuItem item) {
        String esik = metin("esik");
        String eksen_x = metin("x_eksen");
        String eksen_y = metin("y_eksen");
        if (mMap == null || esik.isEmpty() || eksen_x.isEmpty()) {
            return super.onOptionsItemSelected(item);
        }
        // Esik ve eksenler bos ya da sayi degilse eskiden uygulama cokuyordu.
        boolean esikVar = esik.charAt(0) != 'E';
        boolean eksenVar = eksen_x.charAt(0) != 'X';
        if (esikVar && (!sayiMi(esik) || (eksenVar && (!sayiMi(eksen_x) || !sayiMi(eksen_y))))) {
            Toast.makeText(this, "X, Y ve eşik değeri tam sayı olmalı", Toast.LENGTH_SHORT).show();
            return super.onOptionsItemSelected(item);
        }
        if (esikVar && !eksenVar && location == null) {
            Toast.makeText(this, "Konum alınamadı; konum iznini ve GPS'i kontrol edin", Toast.LENGTH_LONG).show();
            return super.onOptionsItemSelected(item);
        }
        mMap.clear();

        if (esik.charAt(0) == 'E') {
            for (int i = 0; i < kampanyalar.size(); i++) {
                if (item.getTitle().toString().toLowerCase().equals(kampanyalar.get(i).getTur().toLowerCase())) {
                    mMap.clear();
                    LatLng latLng = new LatLng(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY());
                    mMap.addMarker(new MarkerOptions()
                            .position(latLng)
                            .title(kampanyalar.get(i).getFirmaAdi())
                            .snippet(kampanyalar.get(i).getFirmaicerik()));
                }
            }
            if (item.getTitle().equals("Hepsi")) {
                mMap.clear();
                for (int i = 0; i < kampanyalar.size(); i++) {
                    LatLng latLng = new LatLng(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY());
                    mMap.addMarker(new MarkerOptions()
                            .position(latLng)
                            .title(kampanyalar.get(i).getFirmaAdi())
                            .snippet(kampanyalar.get(i).getFirmaicerik()));
                }
            }
        }

        if (esik.charAt(0) != 'E') {
            if (eksen_x.charAt(0) == 'X') {
                for (int i = 0; i < kampanyalar.size(); i++) {
                    double bulunan = findDistance(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY(),
                            (int) location.getLatitude(), (int) location.getLongitude());
                    if (item.getTitle().toString().toLowerCase().equals(kampanyalar.get(i).getTur().toLowerCase())
                            && bulunan < Integer.parseInt(esik)) {
                        mMap.clear();
                        LatLng latLng = new LatLng(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY());
                        mMap.addMarker(new MarkerOptions()
                                .position(latLng)
                                .title(kampanyalar.get(i).getFirmaAdi())
                                .snippet(kampanyalar.get(i).getFirmaicerik()));
                    }
                    if (item.getTitle().equals("Hepsi") && bulunan < Integer.parseInt(esik)) {
                        mMap.clear();
                        LatLng latLng = new LatLng(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY());
                        mMap.addMarker(new MarkerOptions()
                                .position(latLng)
                                .title(kampanyalar.get(i).getFirmaAdi())
                                .snippet(kampanyalar.get(i).getFirmaicerik()));
                    }
                }
            } else {
                mMap.clear();
                LatLng latLng1 = new LatLng(Integer.parseInt(eksen_x), Integer.parseInt(eksen_y));
                mMap.addMarker(new MarkerOptions().position(latLng1)
                        .title("Konumum")
                        .icon(BitmapDescriptorFactory.defaultMarker(BitmapDescriptorFactory.HUE_YELLOW)));
                for (int i = 0; i < kampanyalar.size(); i++) {
                    double bulunan = findDistance(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY(),
                            Integer.parseInt(eksen_x), Integer.parseInt(eksen_y));
                    if (item.getTitle().toString().toLowerCase().equals(kampanyalar.get(i).getTur().toLowerCase())
                            && bulunan < Integer.parseInt(esik)) {
                        LatLng latLng = new LatLng(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY());
                        mMap.addMarker(new MarkerOptions()
                                .position(latLng)
                                .title(kampanyalar.get(i).getFirmaAdi())
                                .snippet(kampanyalar.get(i).getFirmaicerik()));
                    }
                    if (item.getTitle().equals("Hepsi") && bulunan < Integer.parseInt(esik)) {
                        LatLng latLng = new LatLng(kampanyalar.get(i).getFirmaX(), kampanyalar.get(i).getFirmaY());
                        mMap.addMarker(new MarkerOptions()
                                .position(latLng)
                                .title(kampanyalar.get(i).getFirmaAdi())
                                .snippet(kampanyalar.get(i).getFirmaicerik()));
                    }
                }
            }
        }
        return super.onOptionsItemSelected(item);
    }

    private String metin(String anahtar) {
        String deger = getIntent().getStringExtra(anahtar);
        return deger == null ? "" : deger.trim();
    }

    private static boolean sayiMi(String s) {
        try {
            Integer.parseInt(s);
            return true;
        } catch (NumberFormatException e) {
            return false;
        }
    }

    public double findDistance(int firstlat, int firstlong, int secondlat, int secondlong) {
        double lat1, lon1, lat2, lon2, dlat, dlon, a, c, dm, dk, mi, km;

        lat1 = firstlat * Math.PI / 180;
        lon1 = firstlong * Math.PI / 180;
        lat2 = secondlat * Math.PI / 180;
        lon2 = secondlong * Math.PI / 180;

        dlat = lat2 - lat1;
        dlon = lon2 - lon1;

        a = Math.pow(Math.sin(dlat / 2), 2) + Math.cos(lat1) * Math.cos(lat2) * Math.pow(Math.sin(dlon / 2), 2);
        c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

        dk = c * Rk;
        km = Math.round(dk);
        return km;
    }
}
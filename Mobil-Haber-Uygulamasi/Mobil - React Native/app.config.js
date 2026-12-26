// app.json'daki ayarlara Android ağ güvenliği ayarını ekler.
const {
  withAndroidManifest,
  withAppBuildGradle,
  withDangerousMod,
  withProjectBuildGradle,
} = require('expo/config-plugins');
const fs = require('fs');
const path = require('path');

const API_URL = process.env.EXPO_PUBLIC_API_URL || 'http://10.0.2.2:8000';

const agAyari = (icerik) =>
  `<?xml version="1.0" encoding="utf-8"?>\n<network-security-config>\n${icerik}</network-security-config>\n`;

/** Şifresiz HTTP'ye yalnızca API sunucusu için izin verir (API https ise hiç vermez). */
function withAgGuvenligi(config) {
  const { protocol, hostname } = new URL(API_URL);
  if (!/^[A-Za-z0-9.-]+$/.test(hostname)) {
    throw new Error(`EXPO_PUBLIC_API_URL geçersiz: ${API_URL}`);
  }
  const istisna =
    protocol === 'https:'
      ? ''
      : `    <domain-config cleartextTrafficPermitted="true">\n        <domain includeSubdomains="false">${hostname}</domain>\n    </domain-config>\n`;

  config = withAndroidManifest(config, (c) => {
    c.modResults.manifest.application[0].$['android:networkSecurityConfig'] =
      '@xml/network_security_config';
    return c;
  });
  return withDangerousMod(config, [
    'android',
    (c) => {
      const yaz = (tur, icerik) => {
        const klasor = path.join(c.modRequest.platformProjectRoot, 'app/src', tur, 'res/xml');
        fs.mkdirSync(klasor, { recursive: true });
        fs.writeFileSync(path.join(klasor, 'network_security_config.xml'), agAyari(icerik));
      };
      yaz('main', `    <base-config cleartextTrafficPermitted="false" />\n${istisna}`);
      // Geliştirme derlemesi Metro sunucusuna HTTP ile bağlanır.
      yaz('debug', '    <base-config cleartextTrafficPermitted="true" />\n');
      return c;
    },
  ]);
}

/** Expo NDK 27.1 ister; GVision ve Flutter projeleriyle aynı (Android Gradle eklentisinin seçtiği) sürüm kullanılır. */
function withNdk(config) {
  return withProjectBuildGradle(config, (c) => {
    const satir = 'apply plugin: "expo-root-project"';
    if (!c.modResults.contents.includes(satir)) {
      throw new Error('android/build.gradle beklenen biçimde değil, NDK sürümü ayarlanamadı');
    }
    c.modResults.contents = c.modResults.contents.replace(
      satir,
      `ext.ndkVersion = "28.2.13676358"\n${satir}`
    );
    return c;
  });
}

/** Expo paketlerinin getirdiği eski gson ve commons-io sürümlerindeki bilinen açıkları kapatır. */
function withGuvenliSurumler(config) {
  return withAppBuildGradle(config, (c) => {
    c.modResults.contents += `
dependencies {
    constraints {
        implementation("com.google.code.gson:gson:2.15.0")     // GHSA-4jrv-ppp4-jm57
        implementation("commons-io:commons-io:2.22.0")         // GHSA-gwrp-pvrq-jmwv
    }
}
`;
    return c;
  });
}

module.exports = ({ config }) => withGuvenliSurumler(withNdk(withAgGuvenligi(config)));

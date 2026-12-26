import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_app/screens/ana_ekran.dart';
import 'package:material_ui/material_ui.dart';

/// Android ayarları google-services.json'dan okur. Windows'ta bu dosya kullanılmaz;
/// değerler derlemede --dart-define-from-file=firebase.windows.json ile verilir.
FirebaseOptions? _masaustuAyarlari() {
  if (!Platform.isWindows) {
    return null;
  }
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  if (apiKey.isEmpty || appId.isEmpty || projectId.isEmpty) {
    throw StateError('Firebase ayarları verilmedi (firebase.windows.json).');
  }
  return const FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: senderId,
    projectId: projectId,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? hata;
  try {
    await Firebase.initializeApp(options: _masaustuAyarlari());
  } catch (e) {
    hata = 'Firebase başlatılamadı. Kendi Firebase ayarlarınızı ekleyip yeniden '
        'derleyin (README).${kDebugMode ? '\n\n$e' : ''}';
  }
  runApp(MyApp(hata: hata));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.hata});

  final String? hata;

  @override
  Widget build(BuildContext context) {
    final hata = this.hata;
    return MaterialApp(
      title: 'YazLAB Taxi',
      theme: ThemeData(useMaterial3: false),
      home: Scaffold(
          appBar: AppBar(
            title: const Center(child: Text('YAZLAB APP')),
          ),
          body: hata == null
              ? const AnaSayfa()
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(hata, textAlign: TextAlign.center),
                  ),
                )),
    );
  }
}

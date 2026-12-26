import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_app/data/data.dart';
import 'package:material_ui/material_ui.dart';

class SorguTipBir extends StatefulWidget {
  const SorguTipBir({super.key});

  @override
  State<SorguTipBir> createState() => _SorguTipBirState();
}

class _SorguTipBirState extends State<SorguTipBir> {
  // Sorgu her cizimde degil, ekran acilirken bir kez yapilir.
  late final Future<QuerySnapshot<Map<String, dynamic>>> users =
      Data().enUzunMesafeGun();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text("Sonuc Ekranı")),
      ),
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: users,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('Something went wrong');
          }

          final data = snapshot.data;
          if (data == null) {
            return const Text("Loading");
          }

          return ListView(
            children: data.docs.map((document) {
              return ListTile(
                title: Text(document.data()['trip_distance'].toString()),
                subtitle:
                    Text(document.data()['tpep_pickup_datetime'].toString()),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

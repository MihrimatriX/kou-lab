import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_app/data/data.dart';
import 'package:material_ui/material_ui.dart';

class SoruTipIki extends StatefulWidget {
  const SoruTipIki(this.tarih1, this.tarih2, {super.key});

  final String tarih1;
  final String tarih2;

  @override
  State<SoruTipIki> createState() => _SoruTipIkiState();
}

class _SoruTipIkiState extends State<SoruTipIki> {
  // Secilen tarihler eskiden bu sinifa hic ulasmiyor, sorgu null ile yapiliyordu.
  late final Future<QuerySnapshot<Map<String, dynamic>>> users =
      Data().enAzMesafe(widget.tarih1, widget.tarih2);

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
                subtitle: Text(document.data()['fare_amount'].toString()),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

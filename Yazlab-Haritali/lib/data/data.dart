import 'package:cloud_firestore/cloud_firestore.dart';

class Data {
  Future<QuerySnapshot<Map<String, dynamic>>> enUzunMesafeGun() {
    return FirebaseFirestore.instance
        .collection("Trip_Data")
        .orderBy("trip_distance", descending: true)
        .limit(5)
        .get();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> enAzMesafe(
      String tarih1, String tarih2) {
    return FirebaseFirestore.instance
        .collection('Trip_Data')
        .where('tpep_pickup_datetime', isGreaterThanOrEqualTo: tarih1)
        .where('tpep_pickup_datetime', isLessThanOrEqualTo: tarih2)
        .orderBy("trip_distance", descending: false)
        .limit(5)
        .get();
  }
}

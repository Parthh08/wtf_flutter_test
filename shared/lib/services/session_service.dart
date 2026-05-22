import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';

final sessionLogsProvider = StreamProvider<List<SessionLog>>((ref) {
  return FirebaseFirestore.instance
      .collection('sessionLogs')
      .orderBy('startedAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => SessionLog.fromJson(doc.data())).toList());
});

class SessionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveSessionLog(SessionLog log) async {
    await _firestore.collection('sessionLogs').doc(log.id).set(log.toJson());
  }
}

final sessionServiceProvider = Provider((ref) => SessionService());

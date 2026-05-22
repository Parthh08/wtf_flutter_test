import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';

final callRequestsProvider = StreamProvider<List<CallRequest>>((ref) {
  return FirebaseFirestore.instance.collection('callRequests').snapshots().map(
    (snapshot) => snapshot.docs.map((doc) => CallRequest.fromJson(doc.data())).toList()
  );
});

class CallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createRequest(CallRequest request) async {
    await _firestore.collection('callRequests').doc(request.id).set(request.toJson());
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    await _firestore.collection('callRequests').doc(requestId).update({'status': status});
  }
}

final callServiceProvider = Provider((ref) => CallService());

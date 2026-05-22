import 'package:uuid/uuid.dart';

class User {
  final String id;
  final String role; // 'member' | 'trainer'
  final String name;
  final String email;
  final String? avatarUrl;
  final String? assignedTrainerId;

  User({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.assignedTrainerId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      role: json['role'],
      name: json['name'],
      email: json['email'],
      avatarUrl: json['avatarUrl'],
      assignedTrainerId: json['assignedTrainerId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'assignedTrainerId': assignedTrainerId,
    };
  }
}

class Message {
  final String id;
  final String chatId; // we can use a combination of memberId_trainerId
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime createdAt;
  String status; // 'sending', 'sent', 'read'

  Message({
    String? id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    DateTime? createdAt,
    this.status = 'sending',
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      chatId: json['chatId'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      text: json['text'],
      createdAt: DateTime.parse(json['createdAt']),
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }
}

class CallRequest {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime requestedAt;
  final DateTime scheduledFor;
  final String note;
  String status; // 'pending', 'approved', 'declined', 'cancelled'

  CallRequest({
    String? id,
    required this.memberId,
    required this.trainerId,
    DateTime? requestedAt,
    required this.scheduledFor,
    required this.note,
    this.status = 'pending',
  })  : id = id ?? const Uuid().v4(),
        requestedAt = requestedAt ?? DateTime.now();

  factory CallRequest.fromJson(Map<String, dynamic> json) {
    return CallRequest(
      id: json['id'],
      memberId: json['memberId'],
      trainerId: json['trainerId'],
      requestedAt: DateTime.parse(json['requestedAt']),
      scheduledFor: DateTime.parse(json['scheduledFor']),
      note: json['note'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberId': memberId,
      'trainerId': trainerId,
      'requestedAt': requestedAt.toIso8601String(),
      'scheduledFor': scheduledFor.toIso8601String(),
      'note': note,
      'status': status,
    };
  }
}

class SessionLog {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSec;
  final int? rating;
  final String? trainerNotes;
  final String? memberNotes;

  SessionLog({
    String? id,
    required this.memberId,
    required this.trainerId,
    required this.startedAt,
    required this.endedAt,
    required this.durationSec,
    this.rating,
    this.trainerNotes,
    this.memberNotes,
  }) : id = id ?? const Uuid().v4();

  factory SessionLog.fromJson(Map<String, dynamic> json) {
    return SessionLog(
      id: json['id'],
      memberId: json['memberId'],
      trainerId: json['trainerId'],
      startedAt: DateTime.parse(json['startedAt']),
      endedAt: DateTime.parse(json['endedAt']),
      durationSec: json['durationSec'],
      rating: json['rating'],
      trainerNotes: json['trainerNotes'],
      memberNotes: json['memberNotes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberId': memberId,
      'trainerId': trainerId,
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt.toIso8601String(),
      'durationSec': durationSec,
      'rating': rating,
      'trainerNotes': trainerNotes,
      'memberNotes': memberNotes,
    };
  }
}

class RoomMeta {
  final String id;
  final String callRequestId;
  final String hmsRoomId;

  RoomMeta({
    required this.id,
    required this.callRequestId,
    required this.hmsRoomId,
  });

  factory RoomMeta.fromJson(Map<String, dynamic> json) {
    return RoomMeta(
      id: json['id'],
      callRequestId: json['callRequestId'],
      hmsRoomId: json['hmsRoomId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'callRequestId': callRequestId,
      'hmsRoomId': hmsRoomId,
    };
  }
}

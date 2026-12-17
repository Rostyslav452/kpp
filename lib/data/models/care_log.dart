import 'package:cloud_firestore/cloud_firestore.dart';

class CareLog {
  const CareLog({
    this.id = '',
    required this.actionType,
    required this.dateTime,
    this.comment = '',
    this.photoUrl,
  });

  final String id;
  final String actionType;
  final DateTime dateTime;
  final String comment;
  final String? photoUrl;

  factory CareLog.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return CareLog(
      id: doc.id,
      actionType: data['actionType'] as String,
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      comment: data['comment'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'actionType': actionType,
        'dateTime': Timestamp.fromDate(dateTime),
        'comment': comment,
        'photoUrl': photoUrl,
      };
}

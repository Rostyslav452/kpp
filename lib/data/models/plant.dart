import 'package:cloud_firestore/cloud_firestore.dart';

class Plant {
  const Plant({
    required this.id,
    required this.userId,
    required this.name,
    required this.species,
    required this.location,
    required this.wateringIntervalDays,
    required this.lightRequirement,
    required this.notes,
    this.photoUrl,
    this.lastWateredAt,
  });

  final String id;
  final String userId;
  final String name;
  final String species;
  final String location;
  final int wateringIntervalDays;
  final String lightRequirement;
  final String notes;
  final String? photoUrl;
  final DateTime? lastWateredAt;

  factory Plant.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Plant(
      id: doc.id,
      userId: data['userId'] as String,
      name: data['name'] as String,
      species: data['species'] as String,
      location: data['location'] as String,
      wateringIntervalDays: data['wateringIntervalDays'] as int,
      lightRequirement: data['lightRequirement'] as String,
      notes: data['notes'] as String,
      photoUrl: data['photoUrl'] as String?,
      lastWateredAt: (data['lastWateredAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'species': species,
        'location': location,
        'wateringIntervalDays': wateringIntervalDays,
        'lightRequirement': lightRequirement,
        'notes': notes,
        'photoUrl': photoUrl,
        'lastWateredAt': lastWateredAt == null ? null : Timestamp.fromDate(lastWateredAt!),
      };

  Plant copyWith({String? photoUrl, DateTime? lastWateredAt}) {
    return Plant(
      id: id,
      userId: userId,
      name: name,
      species: species,
      location: location,
      wateringIntervalDays: wateringIntervalDays,
      lightRequirement: lightRequirement,
      notes: notes,
      photoUrl: photoUrl ?? this.photoUrl,
      lastWateredAt: lastWateredAt ?? this.lastWateredAt,
    );
  }
}

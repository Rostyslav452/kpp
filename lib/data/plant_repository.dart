import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/care_log.dart';
import 'models/plant.dart';

abstract class PlantsRepository {
  Stream<List<Plant>> watchPlants(String userId);
  Future<void> addPlant(Plant plant);
  Future<void> updatePlant(Plant plant);
  Future<void> deletePlant(String id);
  Stream<List<CareLog>> watchCareLogs(String plantId);
  Future<void> addCareLog(String plantId, CareLog log);
}

class FirestorePlantsRepository implements PlantsRepository {
  FirestorePlantsRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _plants => _db.collection('plants');

  CollectionReference<Map<String, dynamic>> _careLogs(String plantId) =>
      _plants.doc(plantId).collection('careLogs');

  @override
  Stream<List<Plant>> watchPlants(String userId) {
    return _plants.where('userId', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs.map(Plant.fromFirestore).toList()
            ..sort((a, b) => a.name.compareTo(b.name)),
        );
  }

  @override
  Future<void> addPlant(Plant plant) =>
      _plants.add({...plant.toMap(), 'createdAt': FieldValue.serverTimestamp()});

  @override
  Future<void> updatePlant(Plant plant) => _plants.doc(plant.id).update(plant.toMap());

  @override
  Future<void> deletePlant(String id) async {
    final logs = await _careLogs(id).get();
    final batch = _db.batch();
    for (final log in logs.docs) {
      batch.delete(log.reference);
    }
    batch.delete(_plants.doc(id));
    await batch.commit();
  }

  @override
  Stream<List<CareLog>> watchCareLogs(String plantId) {
    return _careLogs(plantId)
        .orderBy('dateTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(CareLog.fromFirestore).toList());
  }

  @override
  Future<void> addCareLog(String plantId, CareLog log) => _careLogs(plantId).add(log.toMap());
}

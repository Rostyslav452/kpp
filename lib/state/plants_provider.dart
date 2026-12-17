import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/care_log.dart';
import '../data/models/plant.dart';
import '../data/plant_repository.dart';
import '../data/storage_repository.dart';

class PlantsProvider extends ChangeNotifier {
  PlantsProvider(this._repository, this._storage);

  final PlantsRepository _repository;
  final StorageRepository _storage;

  StreamSubscription<List<Plant>>? _subscription;
  String? _userId;
  List<Plant> _plants = [];
  bool _loading = false;
  String? _error;
  String _query = '';
  bool _saving = false;
  String? _saveError;

  bool get loading => _loading;
  String? get error => _error;
  String get query => _query;
  bool get saving => _saving;
  String? get saveError => _saveError;

  List<Plant> get plants {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _plants;
    return _plants
        .where((p) => p.name.toLowerCase().contains(q) || p.species.toLowerCase().contains(q))
        .toList();
  }

  List<Plant> get todayTasks => _plants.where((p) => needsWater(p) || wateredToday(p)).toList();

  Plant? byId(String id) => _plants.where((p) => p.id == id).firstOrNull;

  static bool wateredToday(Plant plant) {
    final last = plant.lastWateredAt;
    final now = DateTime.now();
    return last != null && last.year == now.year && last.month == now.month && last.day == now.day;
  }

  static bool needsWater(Plant plant) {
    final last = plant.lastWateredAt;
    if (last == null) return true;
    final due = DateTime(last.year, last.month, last.day).add(Duration(days: plant.wateringIntervalDays));
    return !DateTime.now().isBefore(due);
  }

  void setUser(String? userId) {
    if (userId == _userId) return;
    _userId = userId;
    _subscription?.cancel();
    _plants = [];
    _error = null;
    _loading = userId != null;
    if (userId == null) return;
    _subscription = _repository.watchPlants(userId).listen(
      (plants) {
        _plants = plants;
        _loading = false;
        notifyListeners();
      },
      onError: (Object _) {
        _error = 'Could not load your plants. Please try again.';
        _loading = false;
        notifyListeners();
      },
    );
  }

  void retry() {
    final userId = _userId;
    _userId = null;
    setUser(userId);
    notifyListeners();
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void clearSaveError() => _saveError = null;

  Future<bool> savePlant(Plant plant, {PickedImage? photo}) => _run(() async {
        var result = plant;
        if (photo != null) {
          final url = await _storage.uploadImage(folder: 'plants', userId: _userId!, image: photo);
          result = result.copyWith(photoUrl: url);
        }
        if (result.id.isEmpty) {
          await _repository.addPlant(result);
        } else {
          await _repository.updatePlant(result);
        }
      });

  Future<bool> deletePlant(String id) => _run(() => _repository.deletePlant(id));

  Stream<List<CareLog>> careLogs(String plantId) => _repository.watchCareLogs(plantId);

  Future<bool> addCareLog(Plant plant, CareLog log, {PickedImage? photo}) => _run(() async {
        var result = log;
        if (photo != null) {
          final url = await _storage.uploadImage(folder: 'careLogs', userId: _userId!, image: photo);
          result = CareLog(
            actionType: log.actionType,
            dateTime: log.dateTime,
            comment: log.comment,
            photoUrl: url,
          );
        }
        await _repository.addCareLog(plant.id, result);
        final last = plant.lastWateredAt;
        if (log.actionType == 'Watered' && (last == null || log.dateTime.isAfter(last))) {
          await _repository.updatePlant(plant.copyWith(lastWateredAt: log.dateTime));
        }
      });

  Future<bool> water(Plant plant) =>
      addCareLog(plant, CareLog(actionType: 'Watered', dateTime: DateTime.now()));

  Future<bool> _run(Future<void> Function() action) async {
    _saving = true;
    _saveError = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (_) {
      _saveError = 'Could not save changes. Check your connection and try again.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

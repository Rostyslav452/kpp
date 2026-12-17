import 'package:flutter_test/flutter_test.dart';
import 'package:plant/core/env.dart';
import 'package:plant/data/models/plant.dart';

void main() {
  test('Env reads configuration', () {
    expect(['dev', 'prod'], contains(Env.name));
    expect(Env.appName, isNotEmpty);
  });

  test('Plant.toMap contains Firestore fields', () {
    const plant = Plant(
      id: '1',
      userId: 'u1',
      name: 'Sunny',
      species: 'Aloe vera',
      location: 'Kitchen',
      wateringIntervalDays: 7,
      lightRequirement: 'Bright',
      notes: '',
    );
    final map = plant.toMap();
    expect(map['name'], 'Sunny');
    expect(map['wateringIntervalDays'], 7);
    expect(map['lastWateredAt'], isNull);
  });
}

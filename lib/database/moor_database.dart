import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class MedicinesTableData {
  final int? id;
  final String name;
  final String image;
  final String dose;
  final int? stock;
  final int? hour;
  final int? minute;

  MedicinesTableData(
      {this.id,
      required this.name,
      required this.image,
      required this.dose,
      this.stock,
      this.hour,
      this.minute});

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'image': image,
        'dose': dose,
        'stock': stock,
        'hour': hour,
        'minute': minute,
      };

  factory MedicinesTableData.fromMap(Map<String, dynamic> map) =>
      MedicinesTableData(
        id: map['id'] as int?,
        name: map['name'] as String,
        image: map['image'] as String,
        dose: map['dose'] as String,
        stock: map['stock'] as int?,
        hour: map['hour'] as int?,
        minute: map['minute'] as int?,
      );

  @override
  String toString() =>
      'MedicinesTableData(id: $id, name: $name, image: $image, dose: $dose, stock: $stock, hour: $hour, minute: $minute)';
}

class AppDatabase {
  List<MedicinesTableData>? _medicines;
  int _nextId = 1;
  File? _file;

  Future<File> get _dbFile async {
    if (_file != null) return _file!;
    final dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/medicines.json');
    return _file!;
  }

  Future<void> _load() async {
    if (_medicines != null) return;
    final file = await _dbFile;
    if (!await file.exists()) {
      _medicines = [];
      _nextId = 1;
      return;
    }
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    _nextId = json['nextId'] as int? ?? 1;
    _medicines = (json['medicines'] as List)
        .map((e) => MedicinesTableData.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _save() async {
    final file = await _dbFile;
    await file.writeAsString(jsonEncode({
      'nextId': _nextId,
      'medicines': _medicines!.map((m) => m.toMap()).toList(),
    }));
  }

  Future<List<MedicinesTableData>> getAllMedicines() async {
    await _load();
    return List.unmodifiable(_medicines!);
  }

  Future<int> insertMedicine(MedicinesTableData medicine) async {
    await _load();
    final id = _nextId++;
    _medicines!.add(MedicinesTableData(
        id: id,
        name: medicine.name,
        image: medicine.image,
        dose: medicine.dose,
        stock: medicine.stock,
        hour: medicine.hour,
        minute: medicine.minute));
    await _save();
    return id;
  }

  Future<int> updateMedicine(MedicinesTableData medicine) async {
    await _load();
    final idx = _medicines!.indexWhere((m) => m.id == medicine.id);
    if (idx == -1) return 0;
    _medicines![idx] = medicine;
    await _save();
    return 1;
  }

  Future<int> deleteMedicine(MedicinesTableData medicine) async {
    await _load();
    final before = _medicines!.length;
    _medicines!.removeWhere((m) => m.id == medicine.id);
    if (_medicines!.length == before) return 0;
    await _save();
    return 1;
  }

  void invalidateCache() {
    _medicines = null;
  }

  Future<int> decrementStock(int id) async {
    await _load();
    final idx = _medicines!.indexWhere((m) => m.id == id);
    if (idx == -1) return 0;
    final m = _medicines![idx];
    if (m.stock == null || m.stock! <= 0) return 0;
    _medicines![idx] = MedicinesTableData(
      id: m.id,
      name: m.name,
      image: m.image,
      dose: m.dose,
      stock: m.stock! - 1,
      hour: m.hour,
      minute: m.minute,
    );
    await _save();
    return 1;
  }
}

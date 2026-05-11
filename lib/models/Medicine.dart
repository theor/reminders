import 'dart:isolate';
import 'dart:ui';
import 'package:medicinereminder/notifications/NotificationManager.dart';

import '../database/moor_database.dart';
import '../enums/icon_enum.dart';
import 'package:scoped_model/scoped_model.dart';

const _donePortName = 'medicine_reminder.done';

class MedicineModel extends Model with IconMixin {
  final AppDatabase _database = AppDatabase();
  final NotificationManager notificationManager = NotificationManager();
  late final ReceivePort _donePort;

  MedicineModel() {
    _donePort = ReceivePort();
    IsolateNameServer.removePortNameMapping(_donePortName);
    IsolateNameServer.registerPortWithName(_donePort.sendPort, _donePortName);
    _donePort.listen((_) {
      // Background isolate already wrote the decrement to disk.
      // Invalidate our in-memory cache so the next read gets fresh data.
      _database.invalidateCache();
      notifyListeners();
    });
  }

  Future<List<MedicinesTableData>> getMedicineList() async {
    return await _database.getAllMedicines();
  }

  AppDatabase getDatabase() {
    return _database;
  }

  void toggleIconState() {
    toggleState();
    notifyListeners();
  }

  DeleteIconState getIconState() {
    return getCurrentIconState();
  }

  void refreshList() {
    notifyListeners();
  }
}

mixin IconMixin {
  var iconState = DeleteIconState.hide;

  void toggleState() {
    if (iconState == DeleteIconState.hide) {
      iconState = DeleteIconState.show;
    } else {
      iconState = DeleteIconState.hide;
    }
  }

  DeleteIconState getCurrentIconState() {
    return iconState;
  }
}

import '../database/moor_database.dart';
import '../models/Medicine.dart';
import 'package:flutter/material.dart';
import 'package:medicinereminder/l10n/app_localizations.dart';
import 'AddMedicine.dart';
import 'MedicineCard.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:medicinereminder/animations/fade_animation.dart';

class MedicineGridView extends StatelessWidget {
  final List<MedicinesTableData> list;
  const MedicineGridView(this.list, {super.key});

  @override
  Widget build(BuildContext context) {
    return ScopedModelDescendant<MedicineModel>(
        builder: (context, child, model) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        children: list.map((medicine) {
          return InkWell(
            onTap: () => _openEditForm(context, medicine, model),
            onLongPress: () => _showMenu(context, medicine, model),
            child: FadeAnimation(
              .05,
              Card(
                margin: const EdgeInsets.all(10),
                child: MedicineCard(medicine, Colors.white),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  void _openEditForm(
      BuildContext context, MedicinesTableData medicine, MedicineModel model) {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(45), topRight: Radius.circular(45))),
      context: context,
      isScrollControlled: true,
      builder: (ctx) => FadeAnimation(
        .6,
        AddMedicine(
          MediaQuery.of(context).size.height,
          model.getDatabase(),
          model.notificationManager,
          existingMedicine: medicine,
        ),
      ),
    ).then((result) {
      if (result != null) model.refreshList();
    });
  }

  void _showMenu(
      BuildContext context, MedicinesTableData medicine, MedicineModel model) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(l10n.editItem),
              onTap: () {
                Navigator.pop(ctx);
                _openEditForm(context, medicine, model);
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: Text(l10n.editReminderTime),
              onTap: () {
                Navigator.pop(ctx);
                _editReminderTime(context, medicine, model);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: Text(l10n.testNotification),
              onTap: () {
                Navigator.pop(ctx);
                model.notificationManager
                    .testReminder(medicine.id!, medicine.name, medicine.dose,
                        stock: medicine.stock);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context, medicine, model);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, MedicinesTableData medicine, MedicineModel model) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteMedicineTitle),
        content: Text(l10n.deleteConfirm(medicine.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final messenger = ScaffoldMessenger.of(context);
              await model.getDatabase().deleteMedicine(medicine);
              model.notificationManager.removeReminder(medicine.id!);
              model.refreshList();
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.medicineNameDeleted(medicine.name))),
              );
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _editReminderTime(
      BuildContext context, MedicinesTableData medicine, MedicineModel model) {
    final current = (medicine.hour != null && medicine.minute != null)
        ? TimeOfDay(hour: medicine.hour!, minute: medicine.minute!)
        : TimeOfDay.now();
    showTimePicker(context: context, initialTime: current)
        .then((selectedTime) async {
      if (selectedTime == null) return;
      final updated = MedicinesTableData(
        id: medicine.id,
        name: medicine.name,
        dose: medicine.dose,
        image: medicine.image,
        stock: medicine.stock,
        hour: selectedTime.hour,
        minute: selectedTime.minute,
      );
      await model.getDatabase().updateMedicine(updated);
      model.notificationManager.removeReminder(medicine.id!);
      model.notificationManager.showNotificationDaily(
          medicine.id!, medicine.name, medicine.dose,
          selectedTime.hour, selectedTime.minute,
          stock: medicine.stock);
      model.refreshList();
    });
  }
}

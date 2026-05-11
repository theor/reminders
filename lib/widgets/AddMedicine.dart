import 'package:flutter/material.dart';
import 'package:medicinereminder/l10n/app_localizations.dart';
import 'package:medicinereminder/database/moor_database.dart';
import 'package:medicinereminder/notifications/NotificationManager.dart';

class AddMedicine extends StatefulWidget {
  final double height;
  final AppDatabase _database;
  final NotificationManager manager;
  final MedicinesTableData? existingMedicine;

  const AddMedicine(this.height, this._database, this.manager,
      {super.key, this.existingMedicine});

  @override
  State<AddMedicine> createState() => _AddMedicineState();
}

class _AddMedicineState extends State<AddMedicine> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _dose = '';
  int? _stock;

  bool get _isEditing => widget.existingMedicine != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _stock = widget.existingMedicine!.stock;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(25, 20, 25, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                _isEditing ? l10n.editMedicine : l10n.addNewMedicine,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context, null);
                },
                child: Icon(
                  Icons.close,
                  size: 30,
                  color: Theme.of(context).primaryColor.withValues(alpha: .65),
                ),
              )
            ],
          ),
          _buildForm(l10n),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(15),
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
              ),
              onPressed: () => _submit(widget.manager),
              child: Text(
                (_isEditing ? l10n.saveChanges : l10n.addMedicine).toUpperCase(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Form _buildForm(AppLocalizations l10n) {
    const labelsStyle = TextStyle(fontWeight: FontWeight.w400, fontSize: 25);
    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          TextFormField(
            style: const TextStyle(fontSize: 25),
            initialValue: widget.existingMedicine?.name ?? l10n.nameDefault,
            decoration: InputDecoration(
              labelText: l10n.nameLabel,
              labelStyle: labelsStyle,
            ),
            validator: (input) =>
                (input == null || input.length < 5) ? l10n.nameShort : null,
            onSaved: (input) => _name = input ?? '',
          ),
          TextFormField(
            style: const TextStyle(fontSize: 25),
            initialValue: widget.existingMedicine?.dose ?? l10n.doseDefault,
            decoration: InputDecoration(
              labelText: l10n.doseLabel,
              labelStyle: labelsStyle,
            ),
            validator: (input) {
              if (input == null || input.trim().isEmpty) return l10n.doseRequired;
              if (input.length > 50) return l10n.doseTooLong;
              return null;
            },
            onSaved: (input) => _dose = input ?? '',
          ),
          TextFormField(
              style: const TextStyle(fontSize: 25),
              initialValue: widget.existingMedicine?.stock?.toString() ?? l10n.stockDefault,
              decoration: InputDecoration(
                labelText: l10n.stockLabel,
                labelStyle: labelsStyle,
              ),
              keyboardType: TextInputType.number,
              validator: (input) {
                if (input == null || input.trim().isEmpty) return null;
                final val = int.tryParse(input.trim());
                if (val == null || val < 0) return l10n.enterValidNumber;
                return null;
              },
              onSaved: (input) {
                _stock = (input == null || input.trim().isEmpty)
                    ? null
                    : int.tryParse(input.trim());
              },
            ),
        ],
      ),
    );
  }

  void _submit(NotificationManager manager) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (_isEditing) {
        final existing = widget.existingMedicine!;
        final updated = MedicinesTableData(
          id: existing.id,
          name: _name,
          dose: _dose,
          image: existing.image,
          stock: _stock,
          hour: existing.hour,
          minute: existing.minute,
        );
        await widget._database.updateMedicine(updated);
        if (existing.hour != null && existing.minute != null) {
          manager.removeReminder(existing.id!);
          manager.showNotificationDaily(
              existing.id!, _name, _dose, existing.hour!, existing.minute!,
              stock: _stock);
        }
        if (mounted) Navigator.pop(context, updated.id);
        return;
      }

      showTimePicker(
        initialTime: TimeOfDay.now(),
        context: context,
      ).then((selectedTime) async {
        if (selectedTime == null) return;
        final hour = selectedTime.hour;
        final minute = selectedTime.minute;
        final medicineId = await widget._database.insertMedicine(
            MedicinesTableData(
                name: _name,
                dose: _dose,
                image: 'assets/images/pill.png',
                stock: _stock,
                hour: hour,
                minute: minute));
        manager.showNotificationDaily(medicineId, _name, _dose, hour, minute,
            stock: _stock);
        if (mounted) Navigator.pop(context, medicineId);
      });
    }
  }
}

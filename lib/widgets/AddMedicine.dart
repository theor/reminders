import 'package:flutter/material.dart';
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
                _isEditing ? 'Edit Medicine' : 'Add New Medicine',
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
          _buildForm(),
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
                (_isEditing ? 'Save Changes' : 'Add Medicine').toUpperCase(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Form _buildForm() {
    const labelsStyle = TextStyle(fontWeight: FontWeight.w400, fontSize: 25);
    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          TextFormField(
            style: const TextStyle(fontSize: 25),
            initialValue: widget.existingMedicine?.name ?? 'New item',
            decoration: const InputDecoration(
              labelText: 'Name',
              labelStyle: labelsStyle,
            ),
            validator: (input) =>
                (input == null || input.length < 5) ? 'Name is short' : null,
            onSaved: (input) => _name = input ?? '',
          ),
          TextFormField(
            style: const TextStyle(fontSize: 25),
            initialValue: widget.existingMedicine?.dose ?? '1',
            decoration: const InputDecoration(
              labelText: 'Dose',
              labelStyle: labelsStyle,
            ),
            validator: (input) {
              if (input == null || input.trim().isEmpty) return 'Dose is required';
              if (input.length > 50) return 'Dose is too long';
              return null;
            },
            onSaved: (input) => _dose = input ?? '',
          ),
          TextFormField(
              style: const TextStyle(fontSize: 25),
              initialValue: widget.existingMedicine?.stock?.toString() ?? '30',
              decoration: const InputDecoration(
                labelText: 'Stock remaining',
                labelStyle: labelsStyle,
              ),
              keyboardType: TextInputType.number,
              validator: (input) {
                if (input == null || input.trim().isEmpty) return null;
                final val = int.tryParse(input.trim());
                if (val == null || val < 0) return 'Enter a valid number';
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

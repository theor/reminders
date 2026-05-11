import 'package:flutter/material.dart';
import 'package:medicinereminder/l10n/app_localizations.dart';
import 'package:medicinereminder/animations/fade_animation.dart';
import 'package:scoped_model/scoped_model.dart';
import '../database/moor_database.dart';
import '../models/Medicine.dart';

class DeleteIcon extends StatefulWidget {
  const DeleteIcon({super.key});

  @override
  State<DeleteIcon> createState() => _DeleteIconState();
}

class _DeleteIconState extends State<DeleteIcon> {
  Color _color = Colors.grey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Positioned(
        bottom: 20,
        left: 100,
        right: 100,
        child: ScopedModelDescendant<MedicineModel>(
            builder: (context, child, model) {
          return DragTarget<MedicinesTableData>(
            builder: (context, rejectedData, candidateData) {
              return FadeAnimation(
                .5,
                Container(
                  width: 250,
                  height: 220,
                  color: Colors.transparent,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Icon(
                      Icons.delete,
                      color: _color,
                      size: 60,
                    ),
                  ),
                ),
              );
            },
            onWillAcceptWithDetails: (details) {
              setState(() => _color = Colors.red);
              return true;
            },
            onLeave: (v) {
              setState(() => _color = Colors.grey);
            },
            onAcceptWithDetails: (details) {
              final medicine = details.data;
              model.getDatabase().deleteMedicine(medicine);
              model.notificationManager.removeReminder(medicine.id!);
              setState(() => _color = Colors.grey);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(
                    l10n.medicineDeleted,
                    style: const TextStyle(fontSize: 20),
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          );
        }));
  }
}

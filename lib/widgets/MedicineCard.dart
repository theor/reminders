import 'package:flutter/material.dart';
import 'package:medicinereminder/l10n/app_localizations.dart';
import '../database/moor_database.dart';

class MedicineCard extends StatelessWidget {
  final MedicinesTableData medicine;
  final Color color;

  const MedicineCard(this.medicine, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    double width = MediaQuery.of(context).size.width;
    return Container(
      width: 180,
      height: 180,
      color: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            margin: EdgeInsets.all(10),
            width: 50,
            height: 50,
            child: Hero(
              tag: medicine.name,
              child: Image.asset(
                medicine.image,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 5, right: 5),
                child: Text(
                  medicine.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: width * .06),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                medicine.dose.toUpperCase(),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: width * .034,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          if (medicine.hour != null && medicine.minute != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                MaterialLocalizations.of(context).formatTimeOfDay(
                  TimeOfDay(hour: medicine.hour!, minute: medicine.minute!),
                ),
                style: TextStyle(
                  fontSize: width * .03,
                  color: Colors.grey[600],
                ),
              ),
            ),
          if (medicine.stock != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.stockLeft(medicine.stock!),
                style: TextStyle(
                  fontSize: width * .03,
                  color: medicine.stock! <= 5
                      ? Colors.red
                      : Colors.grey[600],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../database/moor_database.dart';

String _formatTime(int hour, int minute) {
  final tod = TimeOfDay(hour: hour, minute: minute);
  final h = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
  final m = minute.toString().padLeft(2, '0');
  final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
  return '$h:$m $period';
}

class MedicineCard extends StatelessWidget {
  final MedicinesTableData medicine;
  final Color color;

  const MedicineCard(this.medicine, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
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
                _formatTime(medicine.hour!, medicine.minute!),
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
                '${medicine.stock} left',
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

import 'package:flutter/material.dart';
import 'package:medicinereminder/l10n/app_localizations.dart';
import 'package:medicinereminder/animations/fade_animation.dart';

class MedicineEmptyState extends StatelessWidget {
  const MedicineEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FadeAnimation(
      .5,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Image.asset(
            'assets/images/pill.png',
            height: 120,
            width: 120,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.noMedicineYet,
            style: const TextStyle(
                fontWeight: FontWeight.w300, fontSize: 16, letterSpacing: 1.2),
          )
        ],
      ),
    );
  }
}

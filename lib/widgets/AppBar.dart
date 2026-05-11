import 'package:flutter/material.dart';
import 'package:medicinereminder/l10n/app_localizations.dart';

class MyAppBar extends StatelessWidget {
  const MyAppBar({
    super.key,
    required this.greenColor,
  });

  final Color greenColor;

  @override
  Widget build(BuildContext context) {
    final deviceWidth = MediaQuery.of(context).size.width;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      color: greenColor,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 25, 10, 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Row(
            children: [
              Image.asset(
                'assets/icon/reminder.png',
                height: deviceWidth * .1,
                width: deviceWidth * .1,
              ),
              const SizedBox(width: 10),
              Text(
                l10n.appBarTitle,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: deviceWidth * .085,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

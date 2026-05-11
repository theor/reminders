import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:medicinereminder/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:medicinereminder/animations/fade_animation.dart';
import 'package:medicinereminder/notifications/NotificationManager.dart';
import 'package:medicinereminder/widgets/AddMedicine.dart';
import 'package:medicinereminder/widgets/MedicineEmptyState.dart';
import 'package:scoped_model/scoped_model.dart';

import 'enums/icon_enum.dart';
import 'models/Medicine.dart';
import 'widgets/AppBar.dart';
import 'widgets/DeleteIcon.dart';
import 'widgets/MedicineGridView.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationManager.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('fr'),
        ],
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xff3593FC),
          colorScheme: ColorScheme.fromSeed(seedColor: Color(0xff3593FC)),
          useMaterial3: true,
        ),
        home: const MyMedicineReminder(),
      ),
    );
  }
}

class MyMedicineReminder extends StatefulWidget {
  @Preview()
  const MyMedicineReminder({super.key});

  @override
  State<MyMedicineReminder> createState() => _MyMedicineReminder();
}

class _MyMedicineReminder extends State<MyMedicineReminder> {
  final MedicineModel _model = MedicineModel();

  @override
  Widget build(BuildContext context) {
    final deviceHeight = MediaQuery.of(context).size.height;
    return ScopedModel<MedicineModel>(
      model: _model,
      child: Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              buildBottomSheet(deviceHeight, _model);
            },
            backgroundColor: Theme.of(context).colorScheme.secondary,
            child: const Icon(
              Icons.add,
              size: 40,
              color: Colors.white,
            ),
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                MyAppBar(
                  greenColor: Theme.of(context).primaryColor,
                ),
                Expanded(
                  child: ScopedModelDescendant<MedicineModel>(
                    builder: (context, child, model) {
                      return Stack(children: <Widget>[
                        buildMedicinesView(context, model),
                        (model.getCurrentIconState() == DeleteIconState.hide)
                            ? Container()
                            : const DeleteIcon()
                      ]);
                    },
                  ),
                )
              ],
            ),
          )),
    );
  }

  FutureBuilder buildMedicinesView(BuildContext context, MedicineModel model) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: model.getMedicineList(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final data = snapshot.data as List;
          if (data.isEmpty) return const Center(child: MedicineEmptyState());
          return MedicineGridView(data.cast());
        }
        if (snapshot.hasError) {
          return Center(
              child: Text(l10n.errorLoadMedicines,
                  style: const TextStyle(color: Colors.red)));
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  void buildBottomSheet(double height, MedicineModel model) async {
    final l10n = AppLocalizations.of(context)!;
    final toastColor = Theme.of(context).colorScheme.secondary;
    var medicineId = await showModalBottomSheet(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(45), topRight: Radius.circular(45))),
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return FadeAnimation(
            .6,
            AddMedicine(height, model.getDatabase(), model.notificationManager),
          );
        });

    if (medicineId != null) {
      Fluttertoast.showToast(
          msg: l10n.medicineAdded,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: toastColor,
          textColor: Colors.white,
          fontSize: 20.0);

      setState(() {});
    }
  }
}

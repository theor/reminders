// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Medicine Reminders';

  @override
  String get appBarTitle => 'Medicine Reminders';

  @override
  String get errorLoadMedicines => 'Couldn\'t load medicines.';

  @override
  String get medicineAdded => 'Medication added!';

  @override
  String get editMedicine => 'Edit Medication';

  @override
  String get addNewMedicine => 'Add New Medication';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get addMedicine => 'Add Medication';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameDefault => 'My medicine';

  @override
  String get nameShort => 'Name is too short';

  @override
  String get doseLabel => 'Dose';

  @override
  String get doseDefault => '1';

  @override
  String get doseRequired => 'Dose is required';

  @override
  String get doseTooLong => 'Dose is too long';

  @override
  String get stockLabel => 'Stock remaining';

  @override
  String get stockDefault => '30';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get editItem => 'Edit medicine';

  @override
  String get editReminderTime => 'Change reminder time';

  @override
  String get testNotification => 'Send test reminder (5 s)';

  @override
  String get delete => 'Delete';

  @override
  String get deleteMedicineTitle => 'Delete Medication';

  @override
  String deleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String medicineNameDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get medicineDeleted => 'Medication deleted';

  @override
  String get noMedicineYet => 'No medicines added yet';

  @override
  String stockLeft(int count) {
    return '$count left';
  }
}

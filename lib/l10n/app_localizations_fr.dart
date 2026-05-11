// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Rappel Médicaments';

  @override
  String get appBarTitle => 'Rappel Médicaments';

  @override
  String get errorLoadMedicines => 'Impossible de charger les médicaments.';

  @override
  String get medicineAdded => 'Le médicament a été ajouté !';

  @override
  String get editMedicine => 'Modifier le médicament';

  @override
  String get addNewMedicine => 'Ajouter un médicament';

  @override
  String get saveChanges => 'Enregistrer';

  @override
  String get addMedicine => 'Ajouter';

  @override
  String get nameLabel => 'Nom';

  @override
  String get nameDefault => 'Nouveau';

  @override
  String get nameShort => 'Nom trop court';

  @override
  String get doseLabel => 'Dose';

  @override
  String get doseDefault => '1';

  @override
  String get doseRequired => 'La dose est requise';

  @override
  String get doseTooLong => 'La dose est trop longue';

  @override
  String get stockLabel => 'Stock restant';

  @override
  String get stockDefault => '30';

  @override
  String get enterValidNumber => 'Entrez un nombre valide';

  @override
  String get editItem => 'Modifier';

  @override
  String get editReminderTime => 'Modifier l\'heure du rappel';

  @override
  String get testNotification => 'Test (dans 5 secondes)';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteMedicineTitle => 'Supprimer le médicament';

  @override
  String deleteConfirm(String name) {
    return 'Supprimer \"$name\" ?';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String medicineNameDeleted(String name) {
    return '$name supprimé';
  }

  @override
  String get medicineDeleted => 'Médicament supprimé';

  @override
  String get noMedicineYet => 'Aucun médicament ajouté';

  @override
  String stockLeft(int count) {
    return '$count restant';
  }
}

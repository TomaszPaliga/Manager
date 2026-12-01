// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Manager';

  @override
  String get welcome => 'Witaj w Managerze!';

  @override
  String get username => 'Login';

  @override
  String get password => 'Hasło';

  @override
  String get enterUsername => 'Wpisz login';

  @override
  String get enterPassword => 'Wpisz hasło';

  @override
  String get logIn => 'Zaloguj się';

  @override
  String get logOut => 'Wyloguj się';

  @override
  String get demoAccount => 'Konto testowe: demo / demo123';

  @override
  String get errorWrongCredentials => 'Zły login lub hasło.';

  @override
  String get errorServerUnreachable =>
      'Brak połączenia z serwerem. Czy jest uruchomiony?';

  @override
  String get errorLoginFailed => 'Nie udało się zalogować. Spróbuj ponownie.';

  @override
  String get errorSessionExpired => 'Sesja wygasła. Zaloguj się ponownie.';

  @override
  String get dashboardTitle => 'Pulpit';

  @override
  String get transactionsTitle => 'Transakcje';

  @override
  String get budgetsTitle => 'Budżety';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get totalBalance => 'Saldo';

  @override
  String get income => 'Przychody';

  @override
  String get expenses => 'Wydatki';

  @override
  String get expense => 'Wydatek';

  @override
  String get recentTransactions => 'Ostatnie transakcje';

  @override
  String transactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '1 transakcja',
    );
    return '$_temp0';
  }

  @override
  String get noTransactions => 'Nie ma jeszcze transakcji.';

  @override
  String get noTransactionsHint =>
      'Nie ma jeszcze transakcji. Dotknij +, żeby dodać pierwszą.';

  @override
  String get addTransaction => 'Dodaj transakcję';

  @override
  String get errorLoadTransactions => 'Nie udało się wczytać transakcji.';

  @override
  String get errorLoadBudgets => 'Nie udało się wczytać budżetów.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get offlineBanner =>
      'Jesteś offline. Widzisz zapisane dane, przeciągnij w dół, żeby odświeżyć.';

  @override
  String get transactionTitle => 'Transakcja';

  @override
  String get edit => 'Edytuj';

  @override
  String get delete => 'Usuń';

  @override
  String get cancel => 'Anuluj';

  @override
  String get deleteQuestion => 'Usunąć tę transakcję?';

  @override
  String get errorDelete => 'Nie udało się usunąć transakcji.';

  @override
  String get transactionGone => 'Ta transakcja już nie istnieje.';

  @override
  String get category => 'Kategoria';

  @override
  String get date => 'Data';

  @override
  String get type => 'Rodzaj';

  @override
  String get note => 'Notatka';

  @override
  String get newTransaction => 'Nowa transakcja';

  @override
  String get editTransaction => 'Edycja transakcji';

  @override
  String get title => 'Nazwa';

  @override
  String get amount => 'Kwota';

  @override
  String get noteOptional => 'Notatka (opcjonalnie)';

  @override
  String get save => 'Zapisz';

  @override
  String get errorSave => 'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get titleRequired => 'Wpisz nazwę';

  @override
  String titleTooLong(int max) {
    return 'Maksymalnie $max znaków';
  }

  @override
  String get amountRequired => 'Wpisz kwotę';

  @override
  String get amountFormat => 'Wpisz liczbę, np. 12,50';

  @override
  String get amountNotPositive => 'Kwota musi być większa od 0';

  @override
  String get amountTooLarge => 'Kwota jest za duża';

  @override
  String get noBudgets => 'Nie ma jeszcze budżetów.';

  @override
  String spentOfLimit(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String overBy(String amount) {
    return 'Przekroczono o $amount';
  }

  @override
  String signedInAs(String username) {
    return 'Zalogowano jako $username';
  }

  @override
  String get theme => 'Motyw';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get savedOnDevice => 'Zapisywane tylko na tym urządzeniu.';

  @override
  String get receipt => 'Paragon';

  @override
  String get noReceipt => 'Brak paragonu.';

  @override
  String get takePhoto => 'Zrób zdjęcie';

  @override
  String get chooseFromGallery => 'Wybierz z galerii';

  @override
  String get receiptSaved => 'Paragon zapisany.';

  @override
  String get receiptUploadFailed =>
      'Nie udało się wysłać paragonu. Spróbuj ponownie.';

  @override
  String get receiptLoadFailed => 'Nie udało się wczytać paragonu.';

  @override
  String get photoDenied =>
      'Brak dostępu do aparatu lub zdjęć. Możesz go włączyć w ustawieniach systemu.';

  @override
  String get photoUnavailable =>
      'Aparat lub galeria nie są dostępne na tym urządzeniu.';

  @override
  String receiptPhotoLabel(String title) {
    return 'Zdjęcie paragonu: $title';
  }

  @override
  String get categorySalary => 'Wypłata';

  @override
  String get categoryGroceries => 'Zakupy spożywcze';

  @override
  String get categoryEatingOut => 'Jedzenie na mieście';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categorySubscriptions => 'Subskrypcje';

  @override
  String get categoryHealth => 'Zdrowie';

  @override
  String get categoryShopping => 'Zakupy';

  @override
  String get categoryBills => 'Rachunki';

  @override
  String get categoryPets => 'Zwierzęta';

  @override
  String get categoryEntertainment => 'Rozrywka';

  @override
  String get categoryOther => 'Inne';

  @override
  String get language => 'Język';
}

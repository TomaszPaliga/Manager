// The language the app is shown in. English by default, the user switches
// with EN / PL on the login screen or in Settings.
enum AppLanguage {
  english('en', 'EN', 'English'),
  polish('pl', 'PL', 'Polski');

  const AppLanguage(this.code, this.shortName, this.nativeName);

  // Locale code for the ARB files
  final String code;

  // Each language is written in itself (the way phones list them), so these
  // two are the same whatever language the app is in and don't go in ARB
  final String shortName;
  final String nativeName;
}

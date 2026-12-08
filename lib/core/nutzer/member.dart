const memberColors = [
  'ffc342',
  '4ac087',
  '2596c7',
  '9482b8',
  'aa8b71',
  'fc9baa',
  'abf47b',
  '9fdbf4',
  'debcdf',
  '97afb9',
];

/// Ein Haushaltsmitglied mit seiner Darstellung in ScrubbIt.
class Member {
  const Member({
    required this.userId,
    required this.name,
    required this.farbe,
    this.icon,
  });

  final String userId;
  final String name;
  final String farbe;
  final String? icon;

  String get zeichen =>
      icon ??
      (name.isEmpty
          ? '?'
          : String.fromCharCode(name.runes.first).toUpperCase());

  Member withFarbe(String farbe) =>
      Member(userId: userId, name: name, farbe: farbe, icon: icon);

  Member withIcon(String? icon) =>
      Member(userId: userId, name: name, farbe: farbe, icon: icon);
}

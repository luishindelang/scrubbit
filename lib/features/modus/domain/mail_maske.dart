/// Erstes Zeichen und Domain, z. B. `f•••••@beispiel.de`.
String maskiereMail(String mail) {
  final at = mail.indexOf('@');
  return at < 1 ? mail : '${mail[0]}•••••${mail.substring(at)}';
}

/// Was das Gutschein-Formular liefert; `farbe` als Hex ohne `#`.
class GutscheinWerte {
  const GutscheinWerte({
    required this.emoji,
    required this.name,
    required this.preis,
    required this.farbe,
  });

  final String emoji;
  final String name;
  final int preis;
  final String farbe;
}

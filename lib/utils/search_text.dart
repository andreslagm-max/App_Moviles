const _withoutAccent = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
};

/// Prepara un texto para comparar búsquedas: sin espacios a los lados, en
/// minúsculas y sin tildes. Así "revision" encuentra "Revisión".
String normalizeForSearch(String text) {
  return text
      .trim()
      .toLowerCase()
      .split('')
      .map((letter) => _withoutAccent[letter] ?? letter)
      .join();
}

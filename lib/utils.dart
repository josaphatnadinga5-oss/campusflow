String capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String firstName(String full) {
  final t = full.trim();
  return t.isEmpty ? '' : t.split(' ').first;
}

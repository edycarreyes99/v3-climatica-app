
// ONLY FOR THE FIRST LETTER
String capitalize(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1);
}

// FOR ALL THE LETTER AFTER A SPACE
String capitalizeWords(String s) {
  if (s.isEmpty) return s;
  return s
      .split(' ')
      .map(
        (word) =>
    word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '',
  )
      .join(' ');
}
enum NoteColor { yellow, pink, purple, mint, blue, grey }

enum Mood {
  great(NoteColor.pink),
  good(NoteColor.yellow),
  okay(NoteColor.mint),
  low(NoteColor.blue),
  rough(NoteColor.purple);

  const Mood(this.color);
  final NoteColor color;
  int get score => values.length - index;
}

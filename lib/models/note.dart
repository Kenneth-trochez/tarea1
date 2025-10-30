// Definimos la clase notas
class Note {
  // El ? indica que el campo puede ser nulo
  final int? id;
  final String text;
  final DateTime fecha;
  final String categoria;

  // Constructor
  Note({
    this.id,
    required this.text,
    required this.fecha,
    required this.categoria,
  });

  // Convertimos la nota a un mapa para guardar en la base de datos
  Map<String, dynamic> toMap() => {
    'id': id,
    'text': text,
    'fecha': fecha.toIso8601String(),
    'categoria': categoria,
  };

  // Creamos una nota a partir de un mapa (por ejemplo, al leer de la base de datos)
  factory Note.fromMap(Map<String, dynamic> m) => Note(
      id: m['id'] as int?,
      text: m['text'] as String,
      fecha: DateTime.parse(m['fecha'] as String),
      categoria: m['categoria'] as String,
      );
}
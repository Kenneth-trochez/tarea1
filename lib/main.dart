import 'package:flutter/material.dart';
import '../models/note.dart';
import '../data/notes_db.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter App',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.light,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16, color: Colors.black87),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple.shade400,
            foregroundColor: Colors.white,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
      home: const MyHomePage(title: '📒 Mis Notas'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _input = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final data = await NotesDb.instance.readAll();
    setState(() {
      _notes = data;
      _loading = false;
    });
  }

  Future<void> _create(String txt, DateTime fecha, String categoria) async {
    if (txt.isEmpty || categoria.isEmpty) return;
    await NotesDb.instance.create(
        Note(text: txt, fecha: fecha, categoria: categoria));
    _input.clear();
    await _reload();
  }

  Future<void> _edit(Note n) async {
    final ctrl = TextEditingController(text: n.text);
    final newText = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('✏️ Editar nota'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, ctrl.text.trim()),
              child: const Text('Guardar')),
        ],
      ),
    );
    if (newText == null || newText.isEmpty) return;
    await NotesDb.instance.update(
      Note(
        id: n.id,
        text: newText,
        fecha: n.fecha,
        categoria: n.categoria,
      ),
    );
    await _reload();
  }

  Future<void> _delete(Note n) async {
    await NotesDb.instance.delete(n.id!);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f3fa),
      appBar: AppBar(
        elevation: 2,
        shadowColor: Colors.deepPurple.withOpacity(0.3),
        backgroundColor: Colors.deepPurple.shade200,
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Campo de entrada
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    decoration: InputDecoration(
                      hintText: 'Escribe una nota...',
                      prefixIcon:
                      const Icon(Icons.edit_note, color: Colors.deepPurple),
                      contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    onSubmitted: (_) async {
                      // diálogo ya existente
                      final textCtrl = TextEditingController(text: _input.text);
                      final catCtrl = TextEditingController();
                      DateTime? selectedDate;

                      final result = await showDialog<bool>(
                        context: context,
                        builder: (_) => StatefulBuilder(
                          builder: (context, setState) => AlertDialog(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            title: const Text('🆕 Nueva nota'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: textCtrl,
                                  decoration: const InputDecoration(
                                      labelText: 'Texto'),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: catCtrl,
                                  decoration: const InputDecoration(
                                      labelText: 'Categoría'),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        selectedDate == null
                                            ? 'Sin fecha seleccionada'
                                            : '📅 ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(2000),
                                          lastDate: DateTime(2100),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            selectedDate = picked;
                                          });
                                        }
                                      },
                                      icon: const Icon(Icons.calendar_today,
                                          size: 18),
                                      label: const Text('Seleccionar'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancelar')),
                              ElevatedButton(
                                onPressed: () {
                                  final txt = textCtrl.text.trim();
                                  final categoria = catCtrl.text.trim();
                                  if (txt.isEmpty ||
                                      categoria.isEmpty ||
                                      selectedDate == null) return;
                                  _create(txt, selectedDate!, categoria);
                                  Navigator.pop(context, true);
                                },
                                child: const Text('Guardar'),
                              ),
                            ],
                          ),
                        ),
                      );
                      if (result == true) {
                        _input.clear();
                        await _reload();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () async {
                    final textCtrl = TextEditingController();
                    final catCtrl = TextEditingController();
                    DateTime? selectedDate;

                    final result = await showDialog<bool>(
                      context: context,
                      builder: (_) => StatefulBuilder(
                        builder: (context, setState) => AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          title: const Text('🆕 Nueva nota'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: textCtrl,
                                decoration:
                                const InputDecoration(labelText: 'Texto'),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: catCtrl,
                                decoration: const InputDecoration(
                                    labelText: 'Categoría'),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      selectedDate == null
                                          ? 'Sin fecha'
                                          : '📅 ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime(2100),
                                      );
                                      if (picked != null) {
                                        setState(() {
                                          selectedDate = picked;
                                        });
                                      }
                                    },
                                    icon: const Icon(Icons.calendar_today,
                                        size: 18),
                                    label: const Text('Fecha'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancelar')),
                            ElevatedButton(
                              onPressed: () {
                                final txt = textCtrl.text.trim();
                                final categoria = catCtrl.text.trim();
                                if (txt.isEmpty ||
                                    categoria.isEmpty ||
                                    selectedDate == null) return;
                                _create(txt, selectedDate!, categoria);
                                Navigator.pop(context, true);
                              },
                              child: const Text('Guardar'),
                            ),
                          ],
                        ),
                      ),
                    );

                    if (result == true) await _reload();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                ),
              ],
            ),
          ),

          // Lista de notas
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: _notes.isEmpty
                  ? const Center(
                  child: Text('📝 No hay notas aún',
                      style: TextStyle(color: Colors.black54)))
                  : ListView.builder(
                itemCount: _notes.length,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemBuilder: (_, i) {
                  final note = _notes[i];
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(
                        vertical: 6, horizontal: 4),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      title: Text(
                        note.text,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      subtitle: Text(
                        '🆔 ${note.id ?? "-"}\n📅 ${note.fecha.day}/${note.fecha.month}/${note.fecha.year}\n🏷️ ${note.categoria}',
                        style: const TextStyle(height: 1.4),
                      ),
                      onTap: () => _edit(note),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent),
                        onPressed: () => _delete(note),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple.shade400,
        onPressed: () {},
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

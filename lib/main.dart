import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'comandos.dart';

void main() => runApp(const ListaVozApp());

class ListaVozApp extends StatelessWidget {
  const ListaVozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista por voz',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const PantallaLista(),
    );
  }
}

class PantallaLista extends StatefulWidget {
  const PantallaLista({super.key});

  @override
  State<PantallaLista> createState() => _PantallaListaState();
}

class _PantallaListaState extends State<PantallaLista> {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  final List<String> _elementos = [];
  int _contador = 0;

  bool _vozDisponible = false;
  bool _escuchando = false;
  String _transcripcion = '';
  String _ultimaOrden = '';

  @override
  void initState() {
    super.initState();
    _iniciarVoz();
  }

  Future<void> _iniciarVoz() async {
    bool ok = false;
    try {
      ok = await _speech.initialize(
        onStatus: (estado) {
          if (estado == 'done' || estado == 'notListening') {
            if (mounted) setState(() => _escuchando = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _escuchando = false);
        },
      );
      await _tts.setLanguage('es-ES');
    } catch (_) {
      ok = false;
    }
    if (mounted) setState(() => _vozDisponible = ok);
  }

  Future<void> _hablar(String texto) async {
    try {
      await _tts.speak(texto);
    } catch (_) {
      // Si falla la síntesis, la app sigue funcionando en pantalla.
    }
  }

  Future<void> _escuchar() async {
    if (!_vozDisponible) return;
    if (_escuchando) {
      await _speech.stop();
      return;
    }
    await _tts.stop();
    setState(() {
      _escuchando = true;
      _transcripcion = '';
    });
    await _speech.listen(
      onResult: _alRecibirResultado,
      localeId: 'es_ES',
      listenFor: const Duration(seconds: 5),
    );
  }

  void _alRecibirResultado(SpeechRecognitionResult r) {
    setState(() => _transcripcion = r.recognizedWords);
    if (r.finalResult) {
      setState(() => _escuchando = false);
      _ejecutar(interpretarComando(r.recognizedWords), r.recognizedWords);
    }
  }

  void _ejecutar(Comando comando, [String oido = '']) {
    switch (comando) {
      case Comando.anadir:
        _anadir();
      case Comando.borrar:
        _borrar();
      case Comando.leer:
        _leer();
      case Comando.ayuda:
        _ayuda();
      case Comando.desconocido:
        _noEntendido(oido);
    }
  }

  void _anadir() {
    _contador++;
    setState(() {
      _elementos.add('Elemento $_contador');
      _ultimaOrden = 'Añadir';
    });
    _hablar('Añadido el elemento $_contador');
  }

  void _borrar() {
    setState(() => _ultimaOrden = 'Borrar');
    if (_elementos.isEmpty) {
      _hablar('La lista está vacía');
      return;
    }
    final n = _elementos.length;
    setState(() => _elementos.removeLast());
    _hablar('Borrado el elemento $n');
  }

  void _leer() {
    setState(() => _ultimaOrden = 'Leer');
    final n = _elementos.length;
    _hablar(n == 1 ? 'Hay 1 elemento' : 'Hay $n elementos');
  }

  void _ayuda() {
    setState(() => _ultimaOrden = 'Ayuda');
    _hablar('Puedes decir: añadir, borrar, leer o ayuda');
  }

  void _noEntendido(String oido) {
    setState(() => _ultimaOrden = 'No entendida');
    final msg = oido.trim().isEmpty
        ? 'No he oído nada. Di «ayuda» para oír las órdenes'
        : 'No he entendido «$oido». Di «ayuda» para oír las órdenes';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Lista por voz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Micrófono + estado
            Center(
              child: IconButton.filled(
                iconSize: 48,
                tooltip: !_vozDisponible
                    ? 'Micrófono no disponible'
                    : _escuchando
                        ? 'Dejar de escuchar'
                        : 'Hablar',
                style: IconButton.styleFrom(
                  backgroundColor:
                      _escuchando ? Colors.red : tema.colorScheme.primary,
                ),
                onPressed: _vozDisponible ? _escuchar : null,
                icon: Icon(_escuchando ? Icons.mic : Icons.mic_none),
              ),
            ),
            const SizedBox(height: 8),
            if (!_vozDisponible)
              Text(
                'El reconocimiento de voz no está disponible: falta el permiso '
                'de micrófono o el servicio de voz. Puedes usar los botones.',
                textAlign: TextAlign.center,
                style: TextStyle(color: tema.colorScheme.error),
              )
            else
              Text(
                _escuchando ? 'Escuchando…' : 'Pulsa el micrófono y di una orden',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 8),
            Text('Transcripción: ${_transcripcion.isEmpty ? '—' : _transcripcion}'),
            Text('Última orden: ${_ultimaOrden.isEmpty ? '—' : _ultimaOrden}'),
            const SizedBox(height: 12),

            // Alternativa táctil
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _anadir,
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir'),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: _borrar,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Borrar'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _leer,
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Leer'),
                ),
              ],
            ),
            const Divider(height: 24),

            // Lista
            Expanded(
              child: _elementos.isEmpty
                  ? const Center(child: Text('La lista está vacía'))
                  : ListView.builder(
                      itemCount: _elementos.length,
                      itemBuilder: (_, i) => ListTile(
                        leading: CircleAvatar(child: Text('${i + 1}')),
                        title: Text(_elementos[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

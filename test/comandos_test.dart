import 'package:flutter_test/flutter_test.dart';
import 'package:lista_voz/comandos.dart';

void main() {
  group('interpretarComando', () {
    test('no distingue mayúsculas', () {
      expect(interpretarComando('AÑADIR'), Comando.anadir);
      expect(interpretarComando('Borrar'), Comando.borrar);
    });

    test('no distingue tildes: añade, anade y AÑADE', () {
      expect(interpretarComando('Añade'), Comando.anadir);
      expect(interpretarComando('anade'), Comando.anadir);
      expect(interpretarComando('AÑADE'), Comando.anadir);
    });

    test('acepta sinónimos de añadir', () {
      for (final p in ['añadir', 'añade', 'nuevo', 'crear']) {
        expect(interpretarComando(p), Comando.anadir, reason: p);
      }
    });

    test('acepta sinónimos de borrar', () {
      for (final p in ['borrar', 'borra', 'eliminar', 'quitar']) {
        expect(interpretarComando(p), Comando.borrar, reason: p);
      }
    });

    test('acepta sinónimos de leer', () {
      for (final p in ['leer', 'lee', 'cuántos', 'lista']) {
        expect(interpretarComando(p), Comando.leer, reason: p);
      }
    });

    test('acepta sinónimos de ayuda', () {
      expect(interpretarComando('ayuda'), Comando.ayuda);
      expect(interpretarComando('comandos'), Comando.ayuda);
    });

    test('reconoce la orden dentro de una frase', () {
      expect(interpretarComando('por favor añade uno'), Comando.anadir);
      expect(interpretarComando('quiero que borres... borra el último'),
          Comando.borrar);
    });

    test('texto desconocido o vacío', () {
      expect(interpretarComando('hola'), Comando.desconocido);
      expect(interpretarComando(''), Comando.desconocido);
      expect(interpretarComando('   '), Comando.desconocido);
    });
  });
}

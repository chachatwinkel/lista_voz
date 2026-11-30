enum Comando { anadir, borrar, leer, ayuda, desconocido }

const Map<String, Comando> _sinonimos = {
  'anadir': Comando.anadir,
  'anade': Comando.anadir,
  'nuevo': Comando.anadir,
  'crear': Comando.anadir,
  'borrar': Comando.borrar,
  'borra': Comando.borrar,
  'eliminar': Comando.borrar,
  'quitar': Comando.borrar,
  'leer': Comando.leer,
  'lee': Comando.leer,
  'cuantos': Comando.leer,
  'lista': Comando.leer,
  'ayuda': Comando.ayuda,
  'comandos': Comando.ayuda,
};

/// Pasa a minúsculas y quita tildes y la ñ.
String normalizar(String texto) {
  const origen = 'áàäâéèëêíìïîóòöôúùüûñ';
  const destino = 'aaaaeeeeiiiioooouuuun';
  final sb = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    final i = origen.indexOf(c);
    sb.write(i >= 0 ? destino[i] : c);
  }
  return sb.toString();
}

/// Devuelve el primer comando reconocido dentro de la frase.
Comando interpretarComando(String texto) {
  final palabras = normalizar(texto)
      .split(RegExp(r'[^a-z0-9]+'))
      .where((p) => p.isNotEmpty);
  for (final p in palabras) {
    final c = _sinonimos[p];
    if (c != null) return c;
  }
  return Comando.desconocido;
}

# Lista controlada por voz

Actividad UT2 · Interfaces naturales · 0488 Desarrollo de interfaces · 2º DAM

App Flutter con una lista de elementos que se maneja con la voz (añadir, borrar, leer y ayuda) y que responde hablando. Todo lo que se hace con la voz se puede hacer también con botones.

## Cómo ejecutarla

```
flutter pub get
flutter test
flutter run
```

## Capturas

| Escuchando | Orden no entendida |
|---|---|
| ![Escuchando](docs/voz1.png) | ![Orden no entendida](docs/voz2.png) |

| Micrófono deshabilitado | Pruebas unitarias |
|---|---|
| ![Sin micrófono](docs/voz3.png) | ![Tests](docs/voz4.png) |

## Reflexión

### 1. ¿El reconocimiento funciona en el dispositivo o envía el audio a un servidor?
En mi prueba con el móvil en modo avión, el reconocimiento **dejó de funcionar** Esto indica que el audio se envía a un servidor . Comparándolo con los criterios de la unidad:

- **Privacidad:** si el reconocimiento es en la nube, el audio del usuario sale del dispositivo y lo procesa un tercero, lo que obliga a informar al usuario y a pedir su consentimiento. En local, el audio no sale del móvil.
- **Coste:** el reconocimiento en la nube de los servicios del sistema es gratuito para el usuario, pero consume datos móviles. Un servicio propio o de terceros tendría coste por uso. En local no hay coste por petición, pero sí espacio de almacenamiento del paquete de idioma.
- **Latencia:** en la nube depende de la conexión, y con mala cobertura tarda más o falla. En local la respuesta es más rápida y estable, aunque puede ser algo menos precisa.
- **Plataforma:** el comportamiento depende del sistema. En Android usa el servicio de reconocimiento que haya instalado (normalmente el de Google), y en iOS el de Apple. En web solo funciona en Chrome/Edge y siempre envía el audio a un servidor. Por eso la app comprueba la disponibilidad con `initialize()` y no da el servicio por supuesto.

### 2. Dos situaciones en las que un usuario no podría usar la voz

1. **Personas con dificultades del habla o mudez**, o que el reconocimiento no entiende bien. La app ofrece los botones *Añadir*, *Borrar* y *Leer*, que hacen exactamente lo mismo que las órdenes de voz.
2. **Entornos ruidosos o donde no se puede hablar** (una biblioteca, una reunión, la calle con mucho ruido). Los botones permiten usar la app en silencio, y además la transcripción y la última orden se ven en pantalla.

Además, si no hay permiso de micrófono o servicio de voz, el botón del micrófono aparece deshabilitado con un texto que explica el motivo y la app sigue funcionando por completo con los botones. Las respuestas habladas también se reflejan en pantalla (la lista), de modo que una persona sorda o con el sonido apagado no pierde información.



# lista_voz

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

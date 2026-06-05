# Identificador de Animales (Animal AR)

Aplicación multiplataforma en **Flutter** y **Dart** que permite tomar una foto (o elegir una de la galería) a un animal y obtener información sobre él: especie, cuidados básicos y curiosidades.

## Características

- **Identificación con IA**: En Android e iOS se usa Google ML Kit para reconocer animales en la imagen (gato, perro, ave, caballo, vaca, oveja, oso, elefante, conejo, etc.).
- **Información y cuidados**: Para cada animal se muestra descripción, lista de cuidados y curiosidades en español.
- **Interfaz**: Colores **#FF5C89** (principal) y **#FDC3D1** (secundario), con gradientes y tarjetas.
- **Multiplataforma**: Mismo código para Android, iOS, Web, Windows, etc. La identificación por cámara/ML Kit solo está disponible en **Android e iOS**; en el resto de plataformas la app permite explorar la galería y ver la información por defecto si se sube una imagen.

## Cómo ejecutar

1. Instala [Flutter](https://docs.flutter.dev/get-started/install).
2. En la raíz del proyecto:
   ```bash
   flutter pub get
   flutter run
   ```
3. Para un dispositivo concreto:
   ```bash
   flutter run -d android
   flutter run -d ios
   flutter run -d chrome
   ```

## Estructura del proyecto

- `lib/main.dart` – Punto de entrada y tema.
- `lib/app_theme.dart` – Colores y tema (FF5C89, FDC3D1).
- `lib/screens/home_screen.dart` – Pantalla principal (tomar foto / galería).
- `lib/screens/result_screen.dart` – Pantalla de resultado con foto e información del animal.
- `lib/services/animal_labeler_service.dart` – Servicio de reconocimiento (ML Kit en móvil, stub en web).
- `lib/data/animal_info.dart` – Modelo y carga de datos de animales.
- `assets/data/animales.json` – Base de datos de animales (nombre, especie, descripción, cuidados, curiosidades).

## Añadir más animales

Edita `assets/data/animales.json` y añade una entrada con `nombre`, `especie`, `descripcion`, `cuidados` (array de strings) y `curiosidades` (array de strings). En `lib/services/animal_labeler_service_io.dart` añade el mapeo de la etiqueta de ML Kit (en inglés) a la clave del JSON (por ejemplo `"goat": "goat"` y la entrada correspondiente en el JSON).

## Requisitos

- Flutter SDK 3.11+
- Android: minSdk 21, permisos de cámara y almacenamiento.
- iOS: descripciones de uso de cámara y fototeca en `Info.plist`.

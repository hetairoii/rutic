# Rutic Anxiety App

Esta es una aplicación Flutter diseñada para ayudar a manejar la ansiedad mediante un chatbot impulsado por IA (Google Gemini).

## Características

*   **Chatbot Empático:** Conversaciones naturales y de apoyo.
*   **Temas Relajantes:** 4 esquemas de color diseñados para transmitir tranquilidad.
*   **Multilenguaje:** Soporte para Español e Inglés (cambia también el idioma del bot).
*   **Persistencia:** Guarda tu historial de chat y preferencias localmente.

## Configuración

Antes de ejecutar la aplicación, debes configurar tu API Key de Google Gemini.

1.  Abre el archivo `lib/providers/app_provider.dart`.
2.  Busca la línea:
    ```dart
    static const String _apiKey = 'TU_API_KEY_AQUI';
    ```
3.  Reemplaza `'TU_API_KEY_AQUI'` por tu clave real (la que empieza con `AIza...`).

## Ejecución

Asegúrate de tener un dispositivo conectado o un emulador corriendo.

```bash
cd rutic_app
flutter pub get
flutter run
```

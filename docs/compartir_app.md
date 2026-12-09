# Compartir ModaPlus

## Android: pruebas directas

El archivo `build/app/outputs/flutter-apk/app-debug.apk` se puede compartir como documento por WhatsApp, copiar por USB o subir a un almacenamiento propio y compartir su enlace. La persona lo descarga, lo abre en Android y autoriza la instalación desde la aplicación con la que abrió el archivo, si el sistema lo solicita.

Esta entrega es una compilación de prueba. La versión `0.1.2+3` conserva el identificador y firma de depuración anteriores para permitir actualizar la app ya instalada en los teléfonos de prueba. No se ha subido ningún archivo ni enviado mensajes desde esta sesión.

Para publicar en Google Play se prepara una versión release con una clave de firma de publicación y un archivo Android App Bundle (`.aab`). La configuración actual utiliza la firma de depuración y debe configurarse para publicación antes de usar Play Console.

Referencia: https://docs.flutter.dev/deployment/android

## iPhone: versión iOS

Un APK es exclusivo de Android: no se instala en iPhone ni se convierte a iOS cambiando la extensión.

El mismo proyecto Flutter tiene una carpeta `ios/`. Los iconos oficiales de ModaPlus y el nombre de la app ya están preparados allí. Para producir una aplicación instalable hacen falta un entorno macOS con Xcode y la configuración de firma de Apple.

Para compartirla con probadores mediante TestFlight:

1. Abrir `ios/Runner.xcworkspace` en Xcode en un Mac con Flutter y las dependencias iOS instaladas.
2. Configurar un Bundle ID propio y el equipo del Apple Developer Program en Signing & Capabilities.
3. Compilar y probar en iOS; generar el archivo con `flutter build ipa` o Product → Archive en Xcode.
4. Subir la compilación a App Store Connect y habilitar TestFlight. Los probadores instalan la aplicación TestFlight y usan la invitación o enlace habilitado. Apple puede requerir revisión para probadores externos.

Desde este PC Windows no se generó un archivo `.ipa` ni se publicó en TestFlight. También puede utilizarse un servicio de compilación en macOS, pero requiere configurar la cuenta y los certificados de Apple.

Referencias:

- https://docs.flutter.dev/deployment/ios
- https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases/

## Logo

Los originales se copiaron de `public/brand/logo.png` e `isotipo.png` de la web local a `assets/brand/`. Se conserva el isotipo sin redibujarlo. El generador `tool/generate_app_icons.dart` prepara los tamaños de Android y del catálogo de Xcode. Los PNG de iOS se exportan RGB sin canal alfa; el primer plano de los iconos adaptativos Android conserva transparencia.

Para regenerar: `flutter test tool/generate_app_icons.dart`.

# Astralia

Aplicación móvil de entretenimiento astrológico y reflexión personal, desarrollada con Flutter para Android y preparada para una futura versión de iOS. Reúne horóscopo, tarot, numerología y herramientas de registro personal en una experiencia multilingüe. Su contenido principal y el diario funcionan con datos almacenados en el dispositivo; no requiere crear una cuenta.

**Autor:** Kevin Stiven Hermosa Maya · **Repositorio previsto:** [Kevinmaya97/Astralia](https://github.com/Kevinmaya97/Astralia)

## Funcionalidades implementadas

- **Inicio y perfil:** bienvenida, perfil opcional con fecha y hora de nacimiento, signo solar calculado y accesos a las secciones principales.
- **Horóscopo:** contenido para los doce signos en siete categorías, con selección estable por fecha y signo. Incluye reflexiones ampliadas y números simbólicos diarios.
- **Tarot:** baraja de 78 cartas, nueve tiradas, revelación de cartas, interpretaciones, favoritos, guardado de lecturas y tarjeta visual para compartir.
- **Universo:** compatibilidad simbólica, numerología, calendario de fases lunares y una vista de carta astral con signo solar y rueda zodiacal.
- **Diario:** notas y lecturas guardadas en el dispositivo, historial, calendario de actividad, exportación en JSON y borrado de datos.
- **Preferencias:** recordatorios locales opcionales, selección de idioma y acceso a información legal y opciones de privacidad.
- **Monetización:** anuncios nativos, intersticiales con límite de frecuencia y contenido ampliado mediante anuncio recompensado voluntario. La solicitud de anuncios se condiciona al flujo de consentimiento de Google UMP.
- **Localización:** interfaz y contenido en español, inglés, portugués, francés, alemán e italiano.

Las fechas y la iluminación del calendario lunar son aproximadas. La carta astral todavía no calcula Luna, ascendente, casas ni posiciones planetarias. Las lecturas y los números son simbólicos y se ofrecen como entretenimiento; no son predicciones ni asesoramiento profesional.

## Tecnologías

| Área | Tecnologías |
| --- | --- |
| Aplicación | Flutter, Dart, Material y Cupertino |
| Estado y navegación | Riverpod, GoRouter |
| Persistencia local | Hive CE, SharedPreferences |
| Idiomas | Flutter localization, archivos ARB, `intl` |
| Servicios del dispositivo | Notificaciones locales, zona horaria, compartir archivos |
| Anuncios y privacidad | Google Mobile Ads, Google UMP |
| Calidad | `flutter analyze`, pruebas con `flutter_test` |

## Arquitectura

El código se organiza por funcionalidades. Cada módulo en `lib/features/` contiene su presentación y, cuando corresponde, el acceso a datos. `lib/app/` define el tema y las rutas; `lib/core/` reúne widgets y cálculos compartidos; `lib/shared/` contiene modelos y proveedores de preferencias y perfil. Los contenidos de horóscopo, tarot y numerología se cargan desde `assets/data/`, mientras que las traducciones se mantienen en `lib/l10n/`.

```text
lib/
├── app/           # Aplicación, tema y navegación
├── core/          # Widgets y utilidades compartidas
├── features/      # Pantallas, estado y repositorios por función
├── l10n/          # Traducciones y código de localización
└── shared/        # Modelos y preferencias
assets/data/        # Contenido local de las lecturas
test/               # Pruebas de navegación y dominio
android/  ios/      # Proyectos nativos
```

No hay un servicio propio de autenticación ni una API de contenido. El perfil y las preferencias se guardan localmente con SharedPreferences; el diario y los favoritos usan Hive CE. Los SDK de publicidad pueden comunicarse con sus servicios según el consentimiento y la configuración del dispositivo.

## Ejecutar en desarrollo

Se necesita una instalación de Flutter compatible con Dart 3.14 o posterior y un entorno Android configurado. Para iOS se requiere macOS con Xcode.

```sh
flutter pub get
flutter gen-l10n
flutter run
```

En compilaciones de depuración, la integración publicitaria usa los identificadores de prueba de Google. Para comprobar el proyecto:

```sh
flutter analyze
flutter test
```

## Configuración privada para una compilación de entrega

Los archivos reales de firma y configuración publicitaria se mantienen fuera de Git. `android/key.properties.example`, `tool/release-config.example.json` e `ios/Flutter/AdMobRelease.xcconfig.example` muestran el formato esperado sin contraseñas ni claves reales. En Android, la compilación de entrega requiere `android/key.properties`, su archivo de firma JKS y los identificadores de unidades publicitarias en `tool/release-config.json`:

```sh
flutter build appbundle --release --dart-define-from-file=tool/release-config.json
```

El App ID público de AdMob para Android está definido en `android/app/build.gradle.kts`; las contraseñas y la clave de firma no deben incluirse en el repositorio. Las claves que hayan estado alguna vez en un historial publicado deben revocarse o sustituirse, aunque se añadan reglas a `.gitignore`.

## Uso de IA durante el desarrollo

OpenAI Codex asistió en la preparación de este repositorio para portafolio: revisión de archivos y posibles secretos, redacción de la documentación y ajuste de `.gitignore`. Estas tareas se revisaron contra el código y no modificaron la interfaz ni las funcionalidades. No se encontró una integración de modelos de IA en la aplicación en tiempo de ejecución. No hay registro suficiente en esta copia para atribuir a una herramienta de IA otras partes del desarrollo.

## Autoría y recursos

Proyecto de **Kevin Stiven Hermosa Maya** ([Kevinmaya97](https://github.com/Kevinmaya97)). Las fuentes Inter y Playfair Display proceden de Google Fonts y conservan sus licencias SIL Open Font License en `assets/fonts/`. La política de privacidad del proyecto se encuentra en `docs/privacy-policy.html`.

El sitio auxiliar de privacidad en `sites/` tiene su propio repositorio Git y queda fuera de este repositorio de la aplicación.

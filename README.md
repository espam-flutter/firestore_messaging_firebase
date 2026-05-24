# Firestore Messaging Firebase

App Flutter con arquitectura **feature-first**, **MVVM**, **Provider** y enrutamiento nativo. Ingesta y lectura en tiempo real de la colección `items` en Cloud Firestore, más notificaciones push con FCM.

## Estructura

```
lib/
├── main.dart
├── app/app.dart
├── core/
│   ├── routing/          # Rutas y claves globales del Navigator
│   └── providers/        # Registro de dependencias
└── features/
    ├── items/            # Dominio, datos y UI (List / Input)
    └── notifications/    # PushNotificationService (FCM)
```

## Configuración Firebase

1. Crea un proyecto en [Firebase Console](https://console.firebase.google.com/).
2. Ejecuta en la raíz del proyecto:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

3. Coloca los archivos generados:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
4. En Firestore, crea la colección `items` (se crea sola al guardar el primer documento).
5. En **Authentication → Sign-in method**, habilita **Anonymous**.
6. Habilita **Cloud Messaging** y, en iOS, capacidades Push + Background Modes → Remote notifications en Xcode.

## FCM y navegación segura

El servicio usa `AppNavigator.navigatorKey` y `scaffoldMessengerKey` en `MaterialApp` para evitar:

> Navigator operation requested with a context that does not include a Navigator

| Escenario | Handler |
|-----------|---------|
| Foreground | `FirebaseMessaging.onMessage` → SnackBar |
| Background (tap) | `onMessageOpenedApp` → `navigateToList()` |
| Terminated | `getInitialMessage()` en `main` + `initialRoute: /` |

El token FCM se imprime en consola al iniciar.

## Ejecutar

```bash
flutter pub get
flutter run
```

# Nube al Día — guía para compilar la app

App en Flutter con un CRUD de servicios monitoreados sobre Cloud Firestore
(Firebase) e inicio de sesión con Firebase Authentication.

> Este código no se compiló en el entorno donde se escribió. Si `flutter analyze`
> marca avisos menores, `dart fix --apply` corrige la mayoría.

## 1. Requisitos

- Flutter SDK (`flutter doctor` sin errores en Flutter y Android toolchain)
- Android Studio con un emulador creado
- Node.js, para instalar las herramientas de Firebase
- Docker, para MobSF

## 2. Crear el proyecto y copiar el código

```bash
flutter create --org com.azgr --platforms=android nube_al_dia
cd nube_al_dia
```

- Copia la carpeta `lib/` de este paquete sobre la del proyecto (reemplaza `main.dart`).
- Copia `firestore.rules` a la raíz del proyecto.
- Borra `test/widget_test.dart` (es la prueba de ejemplo y ya no aplica).

```bash
flutter pub add firebase_core firebase_auth cloud_firestore
```

## 3. Preparar Firebase (consola web)

1. Crea un proyecto en https://console.firebase.google.com
2. Authentication → Método de acceso → activa **Correo electrónico/contraseña**.
3. Authentication → Usuarios → **Agregar usuario** (el correo y la contraseña con los que vas a entrar a la app).
4. Firestore Database → **Crear base de datos** (edición Standard, modo de producción).
5. Firestore → pestaña **Reglas** → pega el contenido de `firestore.rules` → **Publicar**.

## 4. Conectar la app con Firebase

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Elige tu proyecto y la plataforma **android**. El comando genera `lib/firebase_options.dart`.

## 5. Ejecutar

```bash
flutter run
```

Si la compilación pide un SDK mínimo mayor, en `android/app/build.gradle.kts`
cambia `minSdk = flutter.minSdkVersion` por `minSdk = 23`.

## 6. Pruebas

```bash
flutter analyze                      # prueba estática del código
flutter build apk --release          # genera el APK
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

MobSF (análisis estático del APK):

```bash
docker run -it --rm -p 8000:8000 opensecurity/mobile-security-framework-mobsf:latest
```

Abre http://localhost:8000, entra con `mobsf` / `mobsf` y sube el APK.

## 7. Repositorio

```bash
git init
git add .
git commit -m "Nube al Día: CRUD de servicios con Firebase"
git remote add origin https://github.com/TU_USUARIO/nube_al_dia.git
git push -u origin main
```

## Estructura del código

| Archivo | Contenido |
|---|---|
| `lib/main.dart` | Arranque, tema y control de sesión |
| `lib/models/servicio.dart` | Modelo de datos |
| `lib/services/servicios_repo.dart` | Las cuatro operaciones CRUD |
| `lib/screens/login_screen.dart` | Inicio de sesión |
| `lib/screens/home_screen.dart` | Pestañas Estado y Costos |
| `lib/screens/servicio_detalle_screen.dart` | Detalle, editar y borrar |
| `lib/screens/servicio_form_screen.dart` | Formulario para agregar y actualizar |
| `firestore.rules` | Reglas de seguridad de la base de datos |

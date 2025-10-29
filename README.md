# 🌦️ v3-climatica-app

Aplicación móvil oficial de **Climática**, desarrollada con **Flutter** para **Android** y **iOS**.  
Este proyecto forma parte del ecosistema de microservicios y plataformas de **Agroclimática / Climática**, ofreciendo a los usuarios información climática, análisis agrícola y herramientas de campo en tiempo real.

---

## 📌 **Objetivo del Repositorio**

Centralizar el código fuente de la **aplicación móvil v3**, incluyendo:

- Lógica de negocio (Flutter / Dart)
- Interfaces gráficas (UI/UX)
- Comunicación con APIs (REST)
- Gestión de estados
- Configuración de builds para Android e iOS

---

## 🛠️ **Tecnologías Utilizadas**

| Componente      | Tecnología |
|-----------------|------------|
| Framework       | Flutter (Dart) |
| Arquitectura    | MVC / Provider / Riverpod (según definas) |
| Plataforma      | Android & iOS |
| Comunicación    | HTTP / REST |
| Autenticación   | JWT

---

## 🧩 **Integraciones Principales**

- **API v3-climatica-api**
- **Servicios de autenticación**
- **Microservicios climáticos (forecast, score, descriptor, etc.)**

# 📱 Documentación del Proyecto `v3_climatica_app`

## 🧩 Configuración General (`pubspec.yaml`)

El proyecto **v3_climatica_app** está configurado con los siguientes parámetros principales:

| Parámetro | Valor |
|------------|--------|
| **Versión de la App** | `1.0.0+1` |
| **SDK de Dart** | `^3.9.2` |
| **Generación de Localizaciones** | `generate: true` |

---

# 📘 Documentación — Script de Preparación de Entorno Flutter
### Proyecto: `v3_climatica_app`

---

## 🧩 Ubicación del Script

El archivo se encuentra en:

```
tool/dev_setup.dart
```

📁 Estructura del proyecto:
```
v3-climatica-app/
├── lib/
├── assets/
├── tool/
│   └── dev_setup.dart   👈 Aquí está el script
├── pubspec.yaml
```

---

## 🧭 Ubicación en la Terminal

Antes de ejecutar el script, asegúrate de estar **en la raíz del proyecto**, por ejemplo:

```bash
cd D:\Proyectos\v3-climatica-app
```

o en macOS/Linux:

```bash
cd ~/Proyectos/v3-climatica-app
```

---

## ⚙️ Ejecución del Script

Ejecuta el siguiente comando desde la raíz del proyecto:

```bash
dart run tool/dev_setup.dart
```

---

## 🚀 Qué hace el script

El script automatiza la configuración inicial del entorno Flutter, ejecutando una secuencia de comandos en orden.  

## 📄 Ejemplo de Ejecución Completa

```bash
cd D:\Proyectos\v3-climatica-app
dart run tool/dev_setup.dart
```

Salida esperada:
```
🚀 Iniciando preparación del entorno Flutter...
▶️ Ejecutando: flutter clean 
▶️ Ejecutando: .......
✅ Configuración completada exitosamente.
```

# 🚀 Comandos de Compilación y Ejecución

### 🧪 Modo Desarrollo (Debug)

Ejecuta la aplicación en un emulador o dispositivo físico conectado:

```bash
flutter run
```


#### a. 🧩 Android APK (Instalación Directa)

Genera un archivo `.apk` listo para instalar manualmente en dispositivos Android:

```bash
flutter build apk --release
```

#### b. 🏪 Android App Bundle (AAB - Recomendado para Google Play)

Crea un paquete `.aab`, el formato oficial requerido por Google Play Store:

```bash
flutter build appbundle --release
```

#### c. 🍏 iOS IPA (Para App Store)

Genera el archivo `.ipa` necesario para subir a App Store Connect.

> ⚠️ Este comando debe ejecutarse en **macOS** con las herramientas de **Xcode** configuradas.

```bash
flutter build ipa --release
```

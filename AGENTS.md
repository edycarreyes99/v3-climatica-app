# Guía de Arquitectura y Sostenibilidad del Proyecto: Climatica v3

## 1. Resumen Ejecutivo

**Climatica v3** es una aplicación móvil (Flutter) diseñada para ser una herramienta indispensable
para agricultores y productores en Centroamérica. Este documento sirve como una guía técnica y
arquitectónica para el equipo de desarrollo, detallando la estructura del software, los patrones de
diseño implementados y una hoja de ruta para su mantenimiento y escalabilidad.

El objetivo de este documento es asegurar que cualquier desarrollador, nuevo o existente, pueda
comprender rápidamente la base del código, tomar decisiones consistentes y contribuir de manera
efectiva al proyecto.

---

## 2. Arquitectura de Software y Patrones de Diseño

El proyecto emplea una **Arquitectura Limpia (Clean Architecture)** para separar la lógica de
negocio de los detalles de implementación, promoviendo un código mantenible y testeable.

### 2.1. Flujo de Dependencias (`Presentación` → `Dominio` → `Datos`)

```
┌───────────────────┐
│   Presentación    │ (UI, Widgets, Providers)
└─────────┬─────────┘
          ↓
┌───────────────────┐
│      Dominio      │ (Modelos de Negocio, Servicios, Validadores)
└─────────┬─────────┘
          ↓
┌───────────────────┐
│       Datos       │ (Repositorios, API, DAOs, DTOs)
└───────────────────┘
```

- **Capa de Datos (Externa)**: Responsable de la persistencia y recuperación de datos. Interactúa
  con la API REST (usando `Dio`) y la base de datos local (usando `Floor`).
- **Capa de Dominio (Núcleo)**: Contiene la lógica de negocio pura y los modelos de la aplicación (
  ej. `FarmModel`). Es agnóstica a la UI y a las fuentes de datos.
- **Capa de Presentación (Interna)**: Gestiona la UI y la interacción con el usuario. Utiliza el
  patrón `Provider` para manejar el estado y comunicarse con la capa de Dominio.

### 2.2. Patrones de Diseño en Práctica

- **Service Locator**: `get_it` se usa para desacoplar las clases. `locator.dart` actúa como un
  contenedor de inyección de dependencias, registrando servicios, providers y repositorios para que
  puedan ser accedidos globalmente.

- **Repository**: Abstrae las fuentes de datos. Por ejemplo, `FarmService` (en la capa de Dominio)
  utiliza `FarmRepository` (en la capa de Datos) sin saber si los datos se obtienen de una API o de
  la base de datos local. Esto facilita la adición de caching o el cambio de fuentes de datos sin
  afectar la lógica de negocio.

- **Provider como ViewModel**: Cada pantalla con lógica compleja tiene un `ChangeNotifier` (
  Provider) que actúa como `ViewModel`. Este `Provider` (ej. `ChooseFarmLocationProvider`)
  expone el estado a la UI (ej. `isLoading`, `departments`) y delega las acciones del usuario a los
  servicios de la capa de Dominio.

---

## 3. Walkthrough de Módulos Clave

### 3.1. Creación de una Finca

Para ilustrar cómo interactúan las capas, analicemos el flujo de creación de una finca:

1. **UI (`ChooseFarmLocationScreen`)**: El usuario pulsa en el mapa para seleccionar una ubicación.
   Esto dispara un evento que navega a `ManageFarmScreen`, pasando la `LatLng` seleccionada.

2. **UI (`ManageFarmScreen`)**: Esta pantalla permite al usuario introducir los detalles de la
   finca (nombre, área, etc.).
  - `initState` llama a `provider.fetchInitialData()` para cargar catálogos como
    `Departments`, `MeasurementUnits` y `LandTenures` directamente en el provider.
  - Los campos de texto (`ClimaticaTextFieldWidget`) y desplegables (`SearchableDropdown`) están
    vinculados a `TextFieldValidator` en el `ChooseFarmLocationProvider` para una validación robusta
    y reutilizable.

3. **Provider (`ChooseFarmLocationProvider`)**: Al pulsar "Guardar Finca":
  - El método `saveFarm()` es invocado.
  - Se realizan validaciones de formulario a través de los `TextFieldValidator`. Si no son exitosas,
    la UI se enfoca en el campo inválido.
  - Si la validación es exitosa, se cambia el estado a `loading`.
  - Crea un objeto `InsertFarm` (DTO) con los datos de los validadores.
  - Invoca `_farmService.insertFarm(farm)`.

4. **Servicio (`FarmService`)**: El método `insertFarm()` orquesta la lógica de negocio:
  - Obtiene el `userId` de `AuthPreferences`.
  - Crea una `FarmEntity` a partir del DTO.
  - Llama a `farmRepository.insert(farmEntity)` para guardar la finca en la base de datos local,
    asegurando una buena UX al no bloquear al usuario.
  - Verifica la conexión de red. Si hay conexión, llama a `farmController.insert()` para sincronizar
    con el backend.

5. **Controller y Repositorio/DAO**: `FarmController` realiza la llamada POST a `/farm/insert`.
   `FarmRepository` delega la llamada a
   `FarmDao`, que ejecuta la consulta `INSERT` en la base de datos SQLite a través de `Floor`.

6. **Flujo de Retorno**: La UI (en `ManageFarmScreen`) recibe la confirmación del `Provider`,
   muestra un diálogo de éxito y navega a la siguiente pantalla.

### 3.2. Actualización de Perfil de Usuario

1. **UI (`ManageUserInfoScreen`)**: El usuario edita sus datos en el formulario y puede seleccionar
   una nueva foto de perfil desde la cámara o galería.

2. **Provider (`UpdateUserInfoScreenProvider`)**:
  - Gestiona el estado de la pantalla con `UpdateUserInfoState`.
  - Utiliza `TextFieldValidator` para validar los campos del formulario.
  - Al pulsar "Guardar", invoca a `_userService.updateProfile(userModel, image: profileImage)`.
  - Maneja la selección de imágenes, incluyendo la validación del tamaño del archivo.

3. **Servicio (`UserService`)**: El método `updateProfile()` contiene la lógica principal:
  - **Verifica Conectividad**: Usa `NetworkUtil.hasConnection()`.
  - **Flujo Offline**: Si no hay red, llama a `saveUserLocally()` con `needsSync: true`. La imagen (
    si la hay) se guarda en el disco local.
  - **Flujo Online**:
    - Si hay una imagen nueva, la comprime y la sube a un CDN a través de
      `userController.uploadImageToCdn()`.
    - Llama a `userController.updateProfile()` con los datos del usuario y la URL de la imagen del
      CDN.
    - Si la API responde con éxito, llama a `saveUserLocally()` con `needsSync: false` para
      actualizar la base de datos local.

4. **Controller (`UserController`)**:
  - `uploadImageToCdn`: Envía la imagen como `FormData` a un endpoint específico.
  - `updateProfile`: Envía los datos del perfil en formato JSON mediante una petición `PUT` a
    `/user/updateProfile`.

5. **Flujo de Retorno**: El `Provider` actualiza su estado, y la UI reacciona mostrando
   notificaciones (`NotificationService`) de éxito o error.

---

## 4. Estrategia de Calidad y Hoja de Ruta

### 4.1. Mejoras Recientes y Deuda Técnica Abordada

La base de código ha mejorado significativamente gracias a las siguientes refactorizaciones,
abordando la deuda técnica previamente identificada:

- **Sistema de Validación Unificado**: Se introdujo `TextFieldValidator` para centralizar la lógica
  de validación de formularios, reemplazando validaciones manuales y propensas a errores.
- **Consistencia de Datos**: Se eliminaron campos redundantes como `countryId` del módulo `Farm` y
  se fortaleció la integridad de los datos en las entidades de catálogo (`Department`, `LandTenure`,
  etc.) al hacer sus IDs no nulos y dependientes de la API.
- **Simplificación de la Capa de Datos**: Se eliminaron métodos no utilizados de los DAOs y
  Repositorios de `LandTenure` y `MeasurementUnit`.
- **Manejo de Imágenes de Perfil**: Se implementó un flujo robusto para la carga de imágenes,
  incluyendo compresión, subida a CDN y manejo de estado offline.
- **UI y Localización**: Se introdujo `AppSpacing` para estandarizar la UI y se migraron claves de
  localización específicas a versiones genéricas para promover la reutilización.

### 4.2. Hoja de Ruta para Mejoras Futuras

- **Estrategia de Pruebas**: Implementar una estrategia de testing sólida:
  - **Unit Tests**: Para los `Services` de la capa de Dominio y los `Providers` de la capa de
    Presentación.
  - **Widget Tests**: Para los widgets reutilizables y las pantallas para garantizar que la UI se
    renderiza correctamente.
  - **Integration Tests**: Para los flujos críticos como la autenticación, creación de fincas y
    actualización de perfil.

- **Sistema de Sincronización Offline Robusto**: El `UserService` ya implementa una lógica básica de
  `needsSync` para el perfil. Este patrón debe evolucionar hacia una cola de sincronización
  persistente y centralizada. Las operaciones de escritura fallidas (por falta de red) deben ser
  encoladas y reintentadas automáticamente en segundo plano.

- **Modularización**: A medida que la aplicación crezca, considerar la modularización del código por
  feature (ej. `farm_management`, `authentication`, `forecast`). Esto mejorará la organización,
  reducirá los tiempos de compilación y facilitará el trabajo en equipo.

---

## 5. Estado del Análisis

El análisis profundo de los módulos `auth`, `user` y `farm` en las capas de `data`, `domain` y
`presentation` **se ha completado**. Este documento representa el estado actual y detallado del
conocimiento sobre la base del código. El próximo paso recomendado es continuar con la
implementación de las mejoras descritas en la hoja de ruta.

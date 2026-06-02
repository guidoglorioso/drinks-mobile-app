# Drinks Mobile App 🍹

Aplicación móvil desarrollada como proyecto práctico durante la cursada de **Programación de Aplicaciones Móviles**. La aplicación permite gestionar y almacenar información detallada sobre tragos y coctelería, incluyendo sus ingredientes, pasos de preparación, guarniciones (*garnish*) y más.

La información de la app se almacena de forma local, mientras que las imágenes se optimizan mediante el uso de cachés dedicadas para evitar la carga continua desde Internet, mejorando la experiencia de usuario y el consumo de datos.

---

## Características Principales

* **Gestión de Base de Datos Interna:** Almacenamiento local completo para el alta, baja y modificación de la información de los tragos.
* **Sistema de Favoritos:** Permite a los usuarios marcar y acceder rápidamente a sus tragos preferidos.
* **Precarga Automática de Datos:** Al iniciar la app por primera vez, se realiza una inserción automática de tragos semilla mediante un repositorio común para que la app no empiece vacía.
* **Autenticación de Usuarios:** Sistema completo de Login y Registro con validación de datos en tiempo real.
* Personalizacion temas como son paleta de colores, tamaño de fuente, tipo de fuente.
* **Persistencia de Configuración:** Uso de `SharedPreferences` para mantener sesiones de usuario o configuraciones de la app tras los reinicios.
* **Diseño Adaptable y Responsive:** Interfaz gráfica optimizada para visualizarse correctamente en distintos tamaños de pantalla y dispositivos.

---

## Tecnologías Utilizadas

El proyecto fue desarrollado utilizando las herramientas y librerías estándares de la industria para garantizar escalabilidad, rendimiento y una arquitectura limpia en Flutter:

* **Framework Base:** [Flutter](https://flutter.dev/) & [Dart](https://dart.dev/) con enfoque completo en **Material Design 3**.
* **Arquitectura y Gestión de Estado:** [Riverpod (`flutter_riverpod`)](https://riverpod.dev/) para desacoplar la lógica de negocio de la UI mediante estados inmutables y reactivos.
* **Enrutamiento Avanzado:** [GoRouter](https://pub.dev/packages/go_router) para el manejo declarativo de pantallas, subrutas y navegación fluida.
* **Persistencia de Datos (SQL):** [SQFlite](https://pub.dev/packages/sqflite) como motor de base de datos relacional interna para almacenar ingredientes, recetas y configuraciones pesadas de los tragos.
* **Almacenamiento Clave-Valor:** `SharedPreferences` para persistir datos primitivos y ligeros (como sesiones o estados de la configuración).
* **Rendimiento y Multimedia:**  `cached_network_image` para cachear imágenes de internet de en el almacenamiento del dispositivo, reduciendo el consumo de red.
  * `image_picker` para permitir el acceso a la cámara o galería del dispositivo.

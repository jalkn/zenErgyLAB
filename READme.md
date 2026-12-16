# Zenergy Lab - Backend de Captura y Estudio

## Descripción del Proyecto
Zenergy Lab es una plataforma y aplicación móvil optimizada para la captura de contenido en formato vertical (9:16) y la gestión de material multimedia para proyectos creativos y de emprendimiento. Este repositorio contiene el backend desarrollado en Python con FastAPI para la gestión eficiente de los flujos de la aplicación y la integración con Google Drive para el almacenamiento de archivos.

## Stack Tecnológico
* **Backend:** Python, FastAPI
* **Almacenamiento:** Google Drive API (para la subida y organización automática de archivos multimedia por cliente)
* **Entorno:** Asíncrono para un alto rendimiento en la recepción de archivos

## Arquitectura y Estructura
* **Endpoints de Recepción:** Rutas en FastAPI optimizadas para recibir archivos multimedia desde la interfaz móvil.
* **Integración con Google Drive:** Servicio encargado de autenticar y estructurar las carpetas en la nube de forma automatizada.


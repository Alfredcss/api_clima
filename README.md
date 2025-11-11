# 🌦️ Clima API – Consumo de API REST con manejo de secretos

## 📘 Descripción del Proyecto

Este proyecto consiste en una aplicación Flutter que **consume la API REST de OpenWeatherMap** para mostrar el clima actual de una ciudad ingresada por el usuario.  
Se implementan **buenas prácticas de seguridad y manejo de secretos**, así como gestión de estados, validación de entrada y control de errores, cumpliendo con los lineamientos del laboratorio “Consumir una API REST con manejo de secretos”.

---

## 🎯 Objetivo

Integrar una API REST externa de manera segura mediante el uso de variables de entorno y manejo de errores, siguiendo principios de seguridad OWASP y buenas prácticas de desarrollo móvil.

---

## ⚙️ Tecnologías y dependencias

| Dependencia       | Versión | Descripción                                   |
| ----------------- | ------- | --------------------------------------------- |
| `http`            | ^1.2.0  | Realiza peticiones HTTP/HTTPS                 |
| `flutter_dotenv`  | ^5.1.0  | Carga variables de entorno desde `.env`       |
| `cupertino_icons` | ^1.0.8  | Íconos de estilo iOS                          |
| Flutter SDK       | 3.9.x   | Framework de desarrollo móvil multiplataforma |

---

## 🔐 Manejo de Secretos (.env)

La **API Key** de OpenWeather se almacena en un archivo `.env` que **no se sube al repositorio** para proteger credenciales sensibles.

### Ejemplo del archivo `.env`

```env
OPENWEATHER_API_KEY=tu_api_key_aqui
```

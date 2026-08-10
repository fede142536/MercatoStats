# ⚽ MercatoStats — Base de Datos de Scouting y Transferencias en el Fútbol Europeo

![MySQL](https://img.shields.io/badge/Database-MySQL-blue?style=flat&logo=mysql)
![Degree](https://img.shields.io/badge/Degree-Data%20Science-green)
![Status](https://img.shields.io/badge/Status-In%20Development-yellow)

## 📌 Descripción del Proyecto

**MercatoStats** es un proyecto de base de datos relacional desarrollado para la consultora tecnológica homónima. Su objetivo principal es resolver la **fragmentación de datos** en el mercado de pases del fútbol europeo, integrando en un único sistema centralizado el rendimiento deportivo, la situación contractual y la representación legal de los futbolistas.

Este sistema está diseñado para optimizar las decisiones de scouting e inversión, permitiendo consultas analíticas complejas que cruzan métricas de rendimiento avanzadas con variables financieras y contractuales.

---

## 🛠️ Pilares y Arquitectura del Modelo

El sistema se estructura en torno a 4 ejes fundamentales:

1. **Organización Deportiva (`LIGAS`, `EQUIPOS`):** Modelado de las jerarquías de competición y clubes. Incluye soporte para **Temporadas** y atributos derivados para conteo de planteles y totales financieros.
2. **Talento y Representación (`JUGADORES`, `REPRESENTANTES`, `CONTRATOS`):** 
   - Gestión del contrato vigente (relación $1:1$) y representación legal ($1:N$).
   - Módulo de **cesiones/préstamos** mediante banderas booleanas (`cedido`) y doble vinculación de equipos (*Equipo Propietario* y *Equipo Actual*).
   - **Especialización/Jerarquía:** Subdivisión de jugadores según su rol (`ARQUERO` vs. `JUGADOR_CAMPO`) para reflejar la naturaleza de sus métricas.
3. **Módulo de Rendimiento (`ESTADISTICAS`):** Registro detallado de métricas técnicas por temporada (pases, recuperaciones, goles encajados, atajadas, etc.).
4. **Módulo Financiero (`TRANSFERENCIAS`):** Registro de operaciones de compra/venta y préstamos, permitiendo auditar el flujo de dinero entre clubes.

---

## 📊 Diagrama Entidad-Relación (DER)

> *Nota: Puedes adjuntar aquí la imagen de tu diagrama final.*

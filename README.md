# Sistema de Ventas con MySQL

Proyecto de base de datos que simula un sistema real de ventas con control de stock, registro de transacciones y generación de reportes.

---

## Descripción

Este proyecto implementa una base de datos relacional utilizando MySQL para gestionar:

- Clientes
- Productos
- Ventas
- Detalle de ventas

Incluye lógica de negocio mediante procedimientos almacenados y automatización con triggers.

---

## Tecnologías utilizadas

- MySQL
- SQL
- MySQL Workbench
- Visual Studio Code

---

## Funcionalidades principales

- Registro de ventas mediante procedimiento almacenado
- Cálculo automático de totales
- Control de stock automático con triggers
- Validación de stock disponible
- Consultas de reportes (ventas totales, productos más vendidos, ventas por día)

---

## Lógica implementada

### Procedimiento almacenado

- `registrar_venta`
  - Inserta una venta
  - Calcula subtotal
  - Registra detalle de venta
  - Valida stock disponible

### ⚡ Trigger

- `descontar_stock`
  - Se ejecuta automáticamente al registrar una venta
  - Reduce el stock del producto

---

## Consultas destacadas

- Productos más vendidos
- Total de ventas
- Ventas por día

---

## Estructura de la base de datos

- `clientes`
- `productos`
- `ventas`
- `detalle_ventas`

---

## Cómo ejecutar el proyecto

1. Abrir MySQL Workbench
2. Ejecutar el archivo `database.sql`
3. Probar el procedimiento:

```sql
CALL registrar_venta(1, 1, 2);
```

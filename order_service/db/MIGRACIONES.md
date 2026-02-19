# 📊 Migraciones de Base de Datos - Order Service

## 📋 Resumen

Este documento describe todas las migraciones de base de datos para Order Service.

---

## 🗄️ Migraciones Disponibles

### 1. Create Orders (20260218000001)

**Archivo:** `db/migrate/20260218000001_create_orders.rb`

**Descripción:** Crea la tabla principal `orders` con todos los campos necesarios.

**Campos:**
- `id` (UUID, primary key)
- `customer_id` (string, indexado)
- `product_name` (string, not null)
- `quantity` (integer, not null, > 0)
- `price` (decimal, precision 10, scale 2, not null)
- `status` (string, enum, default: 'pending')
- `order_date` (datetime, default: now)
- `created_at`, `updated_at` (timestamps)

**Índices:**
- `customer_id` (simple)
- `customer_id + order_date` (composite)
- `status`
- `order_date`

**Constraints:**
- `quantity > 0` (check constraint)
- `price >= 0` (check constraint)

**Ejecutar:**
```bash
rails db:migrate
```

---

### 2. Create API Keys (20260218000002)

**Archivo:** `db/migrate/20260218000002_create_api_keys.rb`

**Descripción:** Crea la tabla `api_keys` para gestión de claves de API (Feature Flags).

**Campos:**
- `id` (UUID, primary key)
- `key` (string, unique, indexado)
- `name` (string, not null)
- `active` (boolean, default: true)
- `last_used_at` (datetime)
- `created_at`, `updated_at` (timestamps)

**Ejecutar:**
```bash
rails db:migrate
```

---

### 3. Create Flipper Tables (20260218000003)

**Archivo:** `db/migrate/20260218000003_create_flipper_tables.rb`

**Descripción:** Crea las tablas necesarias para Feature Flags con Flipper.

**Tablas:**
- `flipper_features` - Features disponibles
- `flipper_gates` - Configuración de gates por feature

**Ejecutar:**
```bash
rails db:migrate
```

---

## 🔄 Ejecutar Todas las Migraciones

```bash
# Desde el directorio order_service
cd backend/order_service

# Ejecutar todas las migraciones pendientes
rails db:migrate

# Ver estado de migraciones
rails db:migrate:status

# Rollback última migración
rails db:rollback

# Rollback múltiples migraciones
rails db:rollback STEP=3
```

---

## 📝 Crear Nueva Migración

```bash
# Generar nueva migración
rails generate migration NombreMigracion

# Ejemplo: Agregar campo a orders
rails generate migration AddNotesToOrders notes:text
```

---

## 🔍 Verificar Migraciones

```bash
# Ver estado
rails db:migrate:status

# Ver schema actual
rails db:schema:dump
cat db/schema.rb
```

---

## ⚠️ Notas Importantes

1. **UUIDs**: Las tablas usan UUID como primary keys para mejor compatibilidad con microservicios
2. **Índices**: Optimizados para búsquedas frecuentes
3. **Constraints**: Validaciones a nivel de base de datos
4. **Timestamps**: Automáticos con `created_at` y `updated_at`

---

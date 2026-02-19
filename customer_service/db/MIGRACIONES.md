# 📊 Migraciones de Base de Datos - Customer Service

## 📋 Resumen

Este documento describe todas las migraciones de base de datos para Customer Service.

---

## 🗄️ Migraciones Disponibles

### 1. Create Customers (20260218000001)

**Archivo:** `db/migrate/20260218000001_create_customers.rb`

**Descripción:** Crea la tabla principal `customers` con todos los campos necesarios.

**Campos:**
- `id` (UUID, primary key)
- `customer_id` (string, unique, indexado) - ID externo
- `customer_name` (string, not null)
- `email` (string, unique, indexado, validado)
- `phone` (string, opcional)
- `address` (text, not null)
- `orders_count` (integer, default: 0)
- `created_at`, `updated_at` (timestamps)

**Índices:**
- `customer_id` (unique)
- `email` (unique)

**Ejecutar:**
```bash
rails db:migrate
```

---

### 2. Create Processed Events (20260218000002)

**Archivo:** `db/migrate/20260218000002_create_processed_events.rb`

**Descripción:** Crea la tabla `processed_events` para idempotencia en el procesamiento de eventos.

**Campos:**
- `id` (UUID, primary key)
- `event_id` (string, unique, indexado)
- `event_type` (string, not null)
- `processed_at` (datetime, default: now)
- `created_at`, `updated_at` (timestamps)

**Índices:**
- `event_id` (unique)
- `event_type`

**Propósito:** Evitar procesar eventos duplicados de RabbitMQ.

**Ejecutar:**
```bash
rails db:migrate
```

---

## 🔄 Ejecutar Todas las Migraciones

```bash
# Desde el directorio customer_service
cd backend/customer_service

# Ejecutar todas las migraciones pendientes
rails db:migrate

# IMPORTANTE: Ejecutar seeds después de migraciones
rails db:seed

# Ver estado de migraciones
rails db:migrate:status

# Rollback última migración
rails db:rollback
```

---

## 🌱 Seeds

El servicio incluye seeds con **50 clientes de prueba**:

```bash
rails db:seed
```

Los seeds crean clientes con:
- `customer_id` único (UUID)
- `customer_name` generado con Faker
- `email` único
- `address` completa
- `orders_count` aleatorio (0-100)

---

## 📝 Crear Nueva Migración

```bash
# Generar nueva migración
rails generate migration NombreMigracion

# Ejemplo: Agregar campo a customers
rails generate migration AddCompanyToCustomers company:string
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

1. **UUIDs**: Las tablas usan UUID como primary keys
2. **Idempotencia**: Tabla `processed_events` asegura que eventos no se procesen duplicados
3. **Seeds**: Importante ejecutar `rails db:seed` para tener clientes de prueba
4. **Orders Count**: Se actualiza automáticamente cuando se procesan eventos

---

**Migraciones listas para ejecutar. 🗄️**

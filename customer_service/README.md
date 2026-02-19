# Customer Service - Microservicio de Clientes

## 📋 Descripción

**Customer Service** es un microservicio desarrollado en Ruby on Rails que gestiona la información de clientes. Expone una API REST para consultar información de clientes y consume eventos de RabbitMQ para actualizar el contador de pedidos cuando se crean nuevos pedidos.

**Puerto:** 3001  
**Base de Datos:** PostgreSQL  
**Versión Rails:** 7.1+

---

## 🏗️ Arquitectura y Diseño

### ¿Por qué Rails?

Rails fue elegido por las mismas razones que Order Service:
- Desarrollo rápido de APIs REST
- Convenciones claras
- Excelente ecosistema
- API mode perfecto para microservicios
- Testing robusto con RSpec

### Responsabilidades del Servicio

1. **Gestión de Clientes**: Almacenar y servir información de clientes
2. **Consumo de Eventos**: Escuchar eventos de pedidos desde RabbitMQ
3. **Actualización de Contadores**: Actualizar `orders_count` cuando se crean pedidos
4. **Idempotencia**: Asegurar que eventos no se procesen duplicados

### Estructura del Proyecto

```
customer_service/
├── app/
│   ├── controllers/
│   │   ├── api/v1/          # Controladores REST versionados
│   │   └── health_controller.rb   # Health checks
│   ├── models/
│   │   ├── customer.rb      # Modelo principal
│   │   └── processed_event.rb  # Para idempotencia
│   ├── services/            # Service Objects
│   │   └── event_consumer.rb   # Consumo de eventos RabbitMQ
│   ├── serializers/         # Serialización de respuestas
│   │   └── customer_serializer.rb
│   └── jobs/                # Background Jobs (opcional)
│       └── process_order_event_job.rb
├── spec/                    # Tests RSpec
│   ├── models/
│   ├── controllers/
│   ├── services/
│   ├── serializers/
│   └── swagger/            # Tests de Swagger
├── swagger/                # Especificaciones OpenAPI
│   └── v1/
│       └── swagger.yaml
└── config/                 # Configuración Rails
```

---

## 🚀 Instalación y Setup

### Prerequisitos

- Ruby 3.2+
- Rails 7.1+
- PostgreSQL 15+
- RabbitMQ

### Instalación Paso a Paso

#### 1. Instalar Dependencias

```bash
# Desde la raíz del monorepo
cd backend/customer_service

# Instalar gems
bundle install
```

#### 2. Configurar Variables de Entorno

```bash
# Copiar archivo de ejemplo
cp .env.example .env

# Editar .env con tus configuraciones
# Variables importantes:
# - DATABASE_URL
# - RABBITMQ_URL
# - JWT_SECRET
```

#### 3. Configurar Base de Datos

```bash
# Crear base de datos
rails db:create

# Ejecutar migraciones
rails db:migrate

# IMPORTANTE: Ejecutar seeds para tener clientes de prueba
rails db:seed
```

El seed crea **50 clientes de prueba** con datos realistas usando Faker.

#### 4. Iniciar Servidor

```bash
# Desarrollo
rails server -p 3001

# O con variables de entorno
PORT=3001 rails server
```

#### 5. Iniciar Consumer de Eventos (Opcional)

Para procesar eventos de RabbitMQ, necesitas iniciar el consumer:

```ruby
# En consola Rails o script separado
EventConsumer.new.start
```

O usar un background job processor como Sidekiq.

---

## 🔧 Comandos Útiles

### Desarrollo

```bash
# Iniciar servidor
rails server -p 3001

# Consola Rails
rails console

# Ver rutas
rails routes

# Ver clientes en consola
rails console
> Customer.count
> Customer.first
```

### Testing

```bash
# Ejecutar todos los tests
bundle exec rspec

# Tests con cobertura
COVERAGE=true bundle exec rspec

# Ver reporte de cobertura
open coverage/index.html

# Tests específicos
bundle exec rspec spec/models/customer_spec.rb
bundle exec rspec spec/services/event_consumer_spec.rb
```

### Code Quality

```bash
# Linting
bundle exec rubocop

# Security scanning
bundle exec brakeman
bundle exec bundler-audit check
```

### Swagger

```bash
# Generar documentación
bundle exec rspec spec/swagger/
bundle exec rake rswag:specs:swaggerize

# Acceder a Swagger UI
# http://localhost:3001/api-docs
```

---

## 📚 API Endpoints

### REST API

#### Clientes
- `GET /api/v1/customers/:id` - Obtener información del cliente

#### Utilidades
- `GET /health` - Health check
- `GET /ready` - Readiness check

### Swagger

- `GET /api-docs` - Documentación Swagger UI

---

## 🔄 Consumo de Eventos

### Event-Driven Architecture

El servicio consume eventos de RabbitMQ para actualizar el contador de pedidos:

**Eventos Escuchados:**
- `order.created` - Incrementa `orders_count` del cliente
- `order.updated` - Maneja actualizaciones (si es necesario)

### Idempotencia

El servicio implementa idempotencia usando la tabla `processed_events`:

```ruby
# Verificar si evento ya fue procesado
ProcessedEvent.already_processed?(event_id)

# Marcar evento como procesado
ProcessedEvent.create!(
  event_id: event_id,
  event_type: 'order.created'
)
```

Esto asegura que eventos duplicados no actualicen el contador múltiples veces.

---

## 🧪 Testing

### Estructura de Tests

```
spec/
├── models/              # Tests de modelos
├── controllers/        # Tests de controladores
├── services/           # Tests de servicios
├── serializers/        # Tests de serializers
└── swagger/            # Tests de Swagger
```

### Ejecutar Tests

```bash
# Todos los tests
bundle exec rspec

# Con cobertura
COVERAGE=true bundle exec rspec

# Tests específicos
bundle exec rspec spec/models/customer_spec.rb
```

### Cobertura Esperada

- **General:** 80-85%
- **Modelos:** 100%
- **Servicios:** 85%+
- **Controladores:** 90%+

---

## 📊 Datos de Prueba

### Seeds

El servicio incluye seeds con **50 clientes de prueba**:

```bash
rails db:seed
```

Los clientes tienen:
- `customer_id` único (UUID)
- `customer_name` generado con Faker
- `email` único
- `address` completa
- `orders_count` aleatorio (0-100)

### Consultar Clientes

```ruby
# En consola Rails
rails console

# Ver todos los clientes
Customer.all

# Buscar por customer_id
Customer.find_by(customer_id: 'un-id-existente')

# Verificar orders_count
Customer.pluck(:customer_id, :orders_count)
```

---

## 🔧 Configuración

### Variables de Entorno

Ver `.env.example` para todas las variables. Principales:

```env
# Database
DATABASE_URL=postgresql://localhost/customer_service_development

# RabbitMQ
RABBITMQ_URL=amqp://guest:guest@localhost:5672

# Application
RAILS_ENV=development
PORT=3001
SECRET_KEY_BASE=your-secret-key
```

### Base de Datos

El servicio usa un puerto diferente de PostgreSQL (5433) para evitar conflictos con Order Service cuando se ejecutan localmente.

---

## 🔄 Flujo de Eventos

### Cuando Order Service crea un pedido:

1. Order Service publica evento `order.created` a RabbitMQ
2. Customer Service consume el evento
3. Verifica idempotencia (no procesar duplicados)
4. Busca el cliente por `customer_id`
5. Incrementa `orders_count` de forma atómica
6. Marca evento como procesado

### Ejemplo de Evento

```json
{
  "event_type": "order.created",
  "event_version": "1.0",
  "timestamp": "2026-02-18T10:30:00Z",
  "order_id": "uuid-del-pedido",
  "customer_id": "uuid-del-cliente",
  "data": {
    "product_name": "Producto",
    "quantity": 2,
    "price": "99.99"
  }
}
```

---

## 🐛 Troubleshooting

### Error: "Could not connect to database"
```bash
# Verificar que PostgreSQL esté corriendo en puerto 5433
# Verificar DATABASE_URL en .env
rails db:create
```

### Error: "RabbitMQ connection failed"
```bash
# Verificar que RabbitMQ esté corriendo
# Verificar RABBITMQ_URL en .env
rabbitmqctl status
```

### Eventos no se procesan
```bash
# Verificar que el consumer esté corriendo
# Verificar que la cola exista en RabbitMQ
# Revisar logs del servicio
```

### Cliente no encontrado
```bash
# Verificar que el cliente exista en la base de datos
rails console
> Customer.find_by(customer_id: 'el-id-buscado')

# Si no existe, verificar que los seeds se ejecutaron
rails db:seed
```

---

## 📈 Performance

### Optimizaciones

1. **Índices**: Índices en `customer_id` y `email` para búsquedas rápidas
2. **Atomic Updates**: `increment!` y `decrement!` son operaciones atómicas
3. **Idempotencia**: Evita procesamiento duplicado

---

## 🔐 Seguridad

- ✅ Validación de entrada
- ✅ Headers de seguridad
- ✅ Filtrado de datos sensibles en logs
- ✅ Security scanning (Brakeman, bundler-audit)

---

## 📚 Documentación Adicional

- [Swagger UI](http://localhost:3001/api-docs) - Documentación interactiva
- [README Swagger](./README_SWAGGER.md) - Guía de Swagger

---

## 🎯 Decisiones de Diseño

### ¿Por qué Idempotencia?

- Eventos pueden llegar duplicados
- Asegura consistencia de datos
- Previene actualizaciones incorrectas del contador

### ¿Por qué Atomic Updates?

- `increment!` es una operación atómica en PostgreSQL
- Previene race conditions
- Asegura consistencia de datos

### ¿Por qué Seeds con 50 Clientes?

- Facilita testing y desarrollo
- No requiere crear clientes manualmente
- Datos realistas para pruebas

---

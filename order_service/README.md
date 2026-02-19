# Order Service - Microservicio de Pedidos

## 📋 Descripción

**Order Service** es un microservicio desarrollado en Ruby on Rails que gestiona la creación, consulta y gestión de pedidos. Se comunica con Customer Service para validar información de clientes y publica eventos a RabbitMQ cuando se crean pedidos.

**Puerto:** 3000  
**Base de Datos:** PostgreSQL  
**Versión Rails:** 7.1+

---

## 🏗️ Arquitectura y Diseño

### ¿Por qué Rails?

Rails fue elegido por:
- **Rapid Development**: Desarrollo rápido de APIs REST
- **Convenciones**: Convenciones claras que aceleran el desarrollo
- **Ecosistema**: Gran ecosistema de gems y herramientas
- **API Mode**: Rails API mode perfecto para microservicios
- **Testing**: Excelente soporte para testing con RSpec

### Patrones de Diseño Implementados

1. **Service Objects**: Lógica de negocio separada de controladores
   - `OrderCreationService`: Maneja la creación completa de pedidos
   - `OrderQueryService`: Maneja consultas y filtrado

2. **Repository Pattern**: Abstracción de acceso a datos
   - `OrderRepository`: Abstrae queries complejas

3. **Circuit Breaker**: Resiliencia en comunicación con Customer Service
   - `CircuitBreaker`: Previene cascading failures

4. **Event-Driven**: Desacoplamiento mediante eventos
   - `EventPublisher`: Publica eventos a RabbitMQ

### Estructura del Proyecto

```
order_service/
├── app/
│   ├── controllers/
│   │   ├── api/v1/          # Controladores REST versionados
│   │   ├── graphql_controller.rb  # Endpoint GraphQL
│   │   └── health_controller.rb   # Health checks
│   ├── models/
│   │   └── order.rb         # Modelo principal
│   ├── services/            # Service Objects
│   │   ├── order_creation_service.rb
│   │   ├── order_query_service.rb
│   │   ├── customer_service_client.rb
│   │   ├── circuit_breaker.rb
│   │   ├── customer_cache_service.rb
│   │   ├── event_publisher.rb
│   │   ├── jwt_service.rb
│   │   ├── feature_flags.rb
│   │   └── analytics_service.rb
│   ├── repositories/        # Repository Pattern
│   │   └── order_repository.rb
│   ├── serializers/         # Serialización de respuestas
│   │   └── order_serializer.rb
│   ├── graphql/             # Schema GraphQL (Bonus)
│   │   ├── types/
│   │   └── orders_schema.rb
│   └── channels/            # WebSockets (Bonus)
│       └── orders_channel.rb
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
- Redis

### Instalación Paso a Paso

#### 1. Instalar Dependencias

```bash
# Desde la raíz del monorepo
cd backend/order_service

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
# - CUSTOMER_SERVICE_URL
# - RABBITMQ_URL
# - REDIS_URL
# - JWT_SECRET
```

#### 3. Configurar Base de Datos

```bash
# Crear base de datos
rails db:create

# Ejecutar migraciones
rails db:migrate

# (Opcional) Ejecutar seeds si los hay
rails db:seed
```

#### 4. Iniciar Servidor

```bash
# Desarrollo
rails server -p 3000

# O con variables de entorno
PORT=3000 rails server
```

---

## 🔧 Comandos Útiles

### Desarrollo

```bash
# Iniciar servidor
rails server -p 3000

# Consola Rails
rails console

# Generar migración
rails generate migration NombreMigracion

# Ejecutar migraciones pendientes
rails db:migrate

# Rollback última migración
rails db:rollback

# Ver rutas
rails routes

# Ver rutas de API
rails routes | grep api
```

### Testing

```bash
# Ejecutar todos los tests
bundle exec rspec

# Tests con cobertura
COVERAGE=true bundle exec rspec

# Ver reporte de cobertura
open coverage/index.html

# Ejecutar tests específicos
bundle exec rspec spec/models/order_spec.rb
bundle exec rspec spec/services/order_creation_service_spec.rb

# Tests en modo watch
bundle exec rspec --watch
```

### Code Quality

```bash
# Linting con RuboCop
bundle exec rubocop

# Auto-corregir problemas
bundle exec rubocop -a

# Security scanning
bundle exec brakeman
bundle exec bundler-audit check
```

### Swagger

```bash
# Generar documentación desde tests
bundle exec rspec spec/swagger/
bundle exec rake rswag:specs:swaggerize

# Acceder a Swagger UI
# http://localhost:3000/api-docs
```

---

## 📚 API Endpoints

### REST API

#### Autenticación
- `POST /api/v1/auth/login` - Obtener token JWT

#### Pedidos
- `GET /api/v1/orders` - Listar pedidos (con filtros y paginación)
- `POST /api/v1/orders` - Crear nuevo pedido
- `GET /api/v1/orders/:id` - Obtener pedido específico

#### Utilidades
- `GET /api/v1/metrics` - Métricas del servicio
- `GET /api/v1/feature_flags` - Feature flags activas
- `GET /health` - Health check
- `GET /ready` - Readiness check

### GraphQL (Bonus)

- `POST /graphql` - Endpoint GraphQL
- `GET /graphiql` - GraphiQL UI (solo desarrollo)

### Swagger

- `GET /api-docs` - Documentación Swagger UI

---

## 🔐 Autenticación

El servicio usa autenticación JWT. Para obtener un token:

```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"api_key": "tu-api-key"}'
```

Luego usa el token en requests protegidos:

```bash
curl -X GET http://localhost:3000/api/v1/orders \
  -H "Authorization: Bearer <tu-token>"
```

---

## 🧪 Testing

### Estructura de Tests

```
spec/
├── models/              # Tests de modelos
├── controllers/        # Tests de controladores
├── services/           # Tests de servicios
├── serializers/        # Tests de serializers
├── repositories/       # Tests de repositorios
├── swagger/            # Tests de Swagger
└── support/            # Configuración y helpers
```

### Ejecutar Tests

```bash
# Todos los tests
bundle exec rspec

# Con cobertura
COVERAGE=true bundle exec rspec

# Tests específicos
bundle exec rspec spec/models/
bundle exec rspec spec/services/order_creation_service_spec.rb

# Con formato detallado
bundle exec rspec --format documentation
```

### Cobertura Esperada

- **General:** 85-90%
- **Modelos:** 100%
- **Servicios:** 90%+
- **Controladores:** 85%+

---

## 🔄 Comunicación con Otros Servicios

### Customer Service

El servicio se comunica con Customer Service mediante HTTP:

```ruby
# Cliente configurado en app/services/customer_service_client.rb
client = CustomerServiceClient.new
customer = client.get_customer('customer-id')
```

**Características:**
- Circuit Breaker para resiliencia
- Retry con exponential backoff
- Caché con Redis (TTL 5 minutos)
- Timeout configurable

### RabbitMQ

Publica eventos cuando se crean pedidos:

```ruby
# Evento publicado automáticamente al crear pedido
EventPublisher.new.publish_order_created(order)
```

**Eventos:**
- `order.created` - Cuando se crea un pedido
- `order.updated` - Cuando se actualiza un pedido

---

## 📊 Observabilidad

### Logging

Logging estructurado en formato JSON:

```ruby
StructuredLogger.info("Order created", {
  order_id: order.id,
  customer_id: order.customer_id
})
```

### Métricas

Endpoint de métricas disponible en `/api/v1/metrics`:

```bash
curl http://localhost:3000/api/v1/metrics
```

### Health Checks

- `/health` - Health check completo (DB, RabbitMQ, Redis)
- `/ready` - Readiness check (solo DB)

---

## 🎁 Features Bonus Implementadas

### GraphQL
- Schema completo con queries y mutations
- GraphiQL UI en desarrollo
- Endpoint: `/graphql`

### WebSockets
- Action Cable configurado
- Canal `OrdersChannel` para updates en tiempo real

### Feature Flags
- Sistema con Flipper
- Flags: graphql_enabled, websockets_enabled, analytics_enabled, etc.

### Analytics
- Tracking de eventos
- Integración preparada para servicios externos

---

## 🔧 Configuración Avanzada

### Variables de Entorno

Ver `.env.example` para todas las variables disponibles. Principales:

```env
# Database
DATABASE_URL=postgresql://localhost/order_service_development

# Customer Service
CUSTOMER_SERVICE_URL=http://localhost:3001
CUSTOMER_SERVICE_TIMEOUT=5

# RabbitMQ
RABBITMQ_URL=amqp://guest:guest@localhost:5672

# Redis
REDIS_URL=redis://localhost:6379/0

# JWT
JWT_SECRET=your-secret-key
JWT_EXPIRATION=900

# Rate Limiting
RATE_LIMIT_PER_MINUTE=100
RATE_LIMIT_PER_CUSTOMER=50
```

### Rate Limiting

Configurado con Rack::Attack:
- 100 requests/minuto por IP
- 50 requests/minuto por customer_id

---

## 🐛 Troubleshooting

### Error: "Could not connect to database"
```bash
# Verificar que PostgreSQL esté corriendo
# Verificar DATABASE_URL en .env
rails db:create
```

### Error: "Customer Service unavailable"
```bash
# Verificar que Customer Service esté corriendo en puerto 3001
# Verificar CUSTOMER_SERVICE_URL en .env
curl http://localhost:3001/health
```

### Error: "RabbitMQ connection failed"
```bash
# Verificar que RabbitMQ esté corriendo
# Verificar RABBITMQ_URL en .env
rabbitmqctl status
```

### Tests fallan
```bash
# Limpiar base de datos de test
rails db:test:prepare

# Verificar que todas las dependencias estén instaladas
bundle install
```

---

## 📈 Performance

### Optimizaciones Implementadas

1. **Caché Redis**: Información de clientes cacheada (TTL 5 min)
2. **Índices DB**: Índices en campos de búsqueda frecuente
3. **Connection Pooling**: Pool de conexiones configurado
4. **Query Optimization**: Queries optimizadas con scopes

### Monitoreo

- Métricas en `/api/v1/metrics`
- Logging estructurado
- Health checks

---

## 🔐 Seguridad

- ✅ Autenticación JWT
- ✅ Rate limiting
- ✅ Validación de entrada
- ✅ Headers de seguridad
- ✅ Filtrado de datos sensibles en logs
- ✅ Security scanning (Brakeman, bundler-audit)

---

## 📚 Documentación Adicional

- [Swagger UI](http://localhost:3000/api-docs) - Documentación interactiva
- [README Swagger](./README_SWAGGER.md) - Guía de Swagger

---

## 🎯 Decisiones de Diseño

### ¿Por qué Service Objects?

- Separación de responsabilidades
- Lógica de negocio testeable
- Reutilización de código
- Facilita mantenimiento

### ¿Por qué Circuit Breaker?

- Previene cascading failures
- Mejora resiliencia del sistema
- Permite fallback graceful

### ¿Por qué Event-Driven?

- Desacoplamiento de servicios
- Escalabilidad
- Flexibilidad para agregar nuevos consumidores

---

# Backend - Microservicios Rails

## 📋 Descripción

Este directorio contiene **dos microservicios independientes** desarrollados en Ruby on Rails:

1. **Order Service** - Gestión de pedidos (Puerto 3000)
2. **Customer Service** - Gestión de clientes (Puerto 3001)

Cada microservicio es **completamente independiente** y puede ejecutarse por separado, pero están diseñados para trabajar juntos mediante comunicación HTTP y eventos RabbitMQ.

---

## 🏗️ Arquitectura

### Comunicación entre Servicios

```
┌──────────────┐         ┌──────────────┐
│Order Service │────────▶│Customer      │
│   (3000)     │  HTTP   │Service (3001)│
└──────┬───────┘         └──────────────┘
       │
       │ Events (RabbitMQ)
       ▼
  ┌─────────┐
  │RabbitMQ │
  └─────────┘
```

### Servicios de Infraestructura

- **PostgreSQL**: Base de datos para cada microservicio
- **RabbitMQ**: Message broker para eventos
- **Redis**: Caché distribuida (Order Service)

---

## 🚀 Inicio Rápido

### Opción 1: Docker Compose (Recomendado)

```bash
# Desde este directorio
docker-compose up -d

# Esto iniciará:
# - PostgreSQL para Order Service (puerto 5432)
# - PostgreSQL para Customer Service (puerto 5433)
# - RabbitMQ (puerto 5672, UI en 15672)
# - Redis (puerto 6379)
```

Luego seguir las instrucciones de cada servicio individual.

---

## 📁 Estructura

```
backend/
├── order_service/          # Microservicio de Pedidos
│   ├── README.md          # Documentación específica
│   ├── app/               # Código de la aplicación
│   ├── spec/              # Tests
│   ├── swagger/           # Documentación OpenAPI
│   └── ...
│
├── customer_service/      # Microservicio de Clientes
│   ├── README.md          # Documentación específica
│   ├── app/               # Código de la aplicación
│   ├── spec/              # Tests
│   ├── swagger/           # Documentación OpenAPI
│   └── ...
│
├── docker-compose.yml     # Orquestación de servicios
└── SETUP_INSTRUCTIONS.md  # Guía de setup
```

---

## 🔧 Comandos Comunes

### Setup Inicial

```bash
# Order Service
cd order_service
bundle install
rails db:create db:migrate
rails server -p 3000

# Customer Service
cd customer_service
bundle install
rails db:create db:migrate db:seed
rails server -p 3001
```

### Testing

```bash
# Order Service
cd order_service
bundle exec rspec
COVERAGE=true bundle exec rspec

# Customer Service
cd customer_service
bundle exec rspec
COVERAGE=true bundle exec rspec
```

### Swagger

Ambos servicios tienen Swagger UI disponible:
- Order Service: http://localhost:3000/api-docs
- Customer Service: http://localhost:3001/api-docs

---

## 📚 Documentación por Servicio

- [Order Service](./order_service/README.md) - Documentación completa
- [Customer Service](./customer_service/README.md) - Documentación completa
- [Setup Instructions](./SETUP_INSTRUCTIONS.md) - Guía de instalación

---

## 🔄 Flujo de Comunicación

### Crear Pedido

1. Frontend → Order Service: `POST /api/v1/orders`
2. Order Service → Customer Service: `GET /api/v1/customers/:id` (validar cliente)
3. Order Service: Crear pedido en BD
4. Order Service → RabbitMQ: Publicar evento `order.created`
5. Customer Service: Consumir evento y actualizar `orders_count`

### Listar Pedidos

1. Frontend → Order Service: `GET /api/v1/orders?customer_id=X`
2. Order Service: Consultar BD (con caché Redis si aplica)
3. Order Service → Frontend: Retornar pedidos paginados

---

## 🐳 Docker

El `docker-compose.yml` incluye todos los servicios necesarios:

```bash
# Iniciar todo
docker-compose up -d

# Ver logs
docker-compose logs -f

# Detener todo
docker-compose down
```

---

## 🔐 Seguridad

Ambos servicios implementan:
- Autenticación JWT (Order Service)
- Rate limiting
- Validación de entrada
- Headers de seguridad
- Security scanning automatizado

---

## 📊 Observabilidad

- Health checks en `/health` y `/ready`
- Métricas en `/api/v1/metrics` (Order Service)
- Logging estructurado (JSON)
- Request ID para tracing

---

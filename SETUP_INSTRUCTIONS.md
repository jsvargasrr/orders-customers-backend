# Instrucciones de Setup - Backend

## 📋 Requisitos Previos

Antes de comenzar, asegúrate de tener instalado:

1. **Ruby 3.2+**
   - Windows: [RubyInstaller](https://rubyinstaller.org/)
   - macOS: `brew install ruby` o usar rbenv
   - Linux: `sudo apt-get install ruby-full` o usar rbenv

2. **Rails 7.1+**
   ```bash
   gem install rails
   ```

3. **PostgreSQL 15+**
   - [Descargar PostgreSQL](https://www.postgresql.org/download/)

4. **RabbitMQ**
   - Windows: `choco install rabbitmq`
   - macOS: `brew install rabbitmq`
   - Linux: `sudo apt-get install rabbitmq-server`

5. **Redis**
   - Windows: Usar WSL o [descargar Redis](https://github.com/microsoftarchive/redis/releases)
   - macOS: `brew install redis`
   - Linux: `sudo apt-get install redis-server`

6. **Docker y Docker Compose** (Opcional pero recomendado)
   - [Docker Desktop](https://www.docker.com/products/docker-desktop)

## 🚀 Setup Rápido con Docker

La forma más fácil de comenzar es usando Docker:

```bash
# Desde el directorio backend/
docker-compose up -d
```

Esto iniciará:
- PostgreSQL para Order Service (puerto 5432)
- PostgreSQL para Customer Service (puerto 5433)
- RabbitMQ (puerto 5672, management UI en 15672)
- Redis (puerto 6379)

## 📦 Setup Manual

### 1. Order Service

```bash
cd order_service

# Instalar dependencias
bundle install

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus configuraciones

# Crear base de datos
rails db:create
rails db:migrate
rails db:seed

# Iniciar servidor
rails server -p 3000
```

### 2. Customer Service

```bash
cd customer_service

# Instalar dependencias
bundle install

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus configuraciones

# Crear base de datos
rails db:create
rails db:migrate
rails db:seed

# Iniciar servidor
rails server -p 3001
```

## 🧪 Ejecutar Tests

```bash
# Order Service
cd order_service
bundle exec rspec

# Customer Service
cd customer_service
bundle exec rspec
```

## 🔧 Troubleshooting

### Error: "Could not find gem"
```bash
bundle install
```

### Error: "Database does not exist"
```bash
rails db:create
rails db:migrate
```

### Error: "Connection refused" (RabbitMQ/Redis)
Asegúrate de que los servicios estén corriendo:
```bash
# RabbitMQ
rabbitmq-server

# Redis
redis-server
```

### Error: "Port already in use"
Cambia el puerto en `.env` o detén el proceso que está usando el puerto.


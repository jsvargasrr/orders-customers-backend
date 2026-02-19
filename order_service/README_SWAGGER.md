# 📚 Swagger/OpenAPI Documentation

## 🚀 Acceso a la Documentación

Una vez que el servicio esté corriendo, puedes acceder a la documentación Swagger en:

**URL:** http://localhost:3000/api-docs

## 📋 Generar Documentación

### Opción 1: Desde Tests (Recomendado)

Los tests de Swagger generan automáticamente la documentación:

```bash
# Ejecutar tests de Swagger
bundle exec rspec spec/swagger/

# Generar archivo YAML
bundle exec rake rswag:specs:swaggerize
```

### Opción 2: Manual

El archivo `swagger/v1/swagger.yaml` contiene la especificación OpenAPI completa.

## 🔧 Configuración

La documentación está configurada en:
- `config/initializers/rswag.rb` - Configuración de UI
- `config/initializers/rswag_api.rb` - Configuración de API
- `spec/swagger_helper.rb` - Configuración de tests

## 📝 Endpoints Documentados

- `GET /api/v1/orders` - Listar pedidos
- `POST /api/v1/orders` - Crear pedido
- `GET /api/v1/orders/{id}` - Obtener pedido
- `POST /api/v1/auth/login` - Autenticación
- `GET /health` - Health check

## 🎯 Características

- ✅ Interfaz interactiva para probar endpoints
- ✅ Esquemas de request/response documentados
- ✅ Ejemplos de uso
- ✅ Autenticación JWT configurada
- ✅ Validación de parámetros

## 🔐 Autenticación en Swagger

Para probar endpoints protegidos:

1. Primero ejecuta `POST /api/v1/auth/login` con tu API key
2. Copia el token recibido
3. Haz clic en el botón "Authorize" en Swagger UI
4. Ingresa: `Bearer <tu-token>`
5. Ahora puedes probar los endpoints protegidos

---

**¡Documentación API completa y lista para usar! 📖**

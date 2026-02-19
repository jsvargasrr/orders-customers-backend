# 📚 Swagger/OpenAPI Documentation

## 🚀 Acceso a la Documentación

Una vez que el servicio esté corriendo, puedes acceder a la documentación Swagger en:

**URL:** http://localhost:3001/api-docs

## 📋 Generar Documentación

```bash
# Ejecutar tests de Swagger
bundle exec rspec spec/swagger/

# Generar archivo YAML
bundle exec rake rswag:specs:swaggerize
```

## 📝 Endpoints Documentados

- `GET /api/v1/customers/{id}` - Obtener información del cliente
- `GET /health` - Health check

---

**¡Documentación API completa! 📖**

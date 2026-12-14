# Marketplace de Alojamientos

[![CI](https://github.com/JustinNarvaez/marketplace-alojamientos/actions/workflows/ci.yml/badge.svg)](https://github.com/JustinNarvaez/marketplace-alojamientos/actions/workflows/ci.yml)
[![Quality Gate](https://sonarcloud.io/api/project_badges/measure?project=JustinNarvaez_marketplace-alojamientos&metric=alert_status)](https://sonarcloud.io/project/overview?id=JustinNarvaez_marketplace-alojamientos)
[![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-green.svg)](LICENSE)

Plataforma web de reservas tipo Airbnb: un **anfitrión** publica un alojamiento y un **huésped** lo busca, lo cotiza, lo reserva y lo paga en línea. Incluye cancelaciones con política de devolución, reseñas y un panel de administración.

> **English summary:** full-stack lodging marketplace (Java 25, Spring Boot 4, PostgreSQL 18, React/TypeScript). Built by a team of three for a university software engineering course, with CI on GitHub Actions, a SonarCloud quality gate and 440 automated tests. Inversiones LR is a fictional client used as a case study.

<!-- Capturas: agregar aquí 3 o 4 imágenes de docs/img/ (búsqueda, detalle, pago, panel admin) -->

## Stack

| Capa | Tecnología |
|---|---|
| Backend | Java 25, Spring Boot 4.1.1 (Web MVC, Data JPA, Security, Validation), Maven |
| Base de datos | PostgreSQL 18, migraciones con Flyway |
| Autenticación | JWT sin estado, contraseñas con BCrypt, roles Huésped / Anfitrión / Administrador |
| Frontend | React 19, TypeScript, Vite, Material UI. Se compila dentro del jar de Spring Boot |
| Pagos | Stripe en modo de pruebas, confirmado por webhook |
| Calidad | JUnit 5 y MockMvc (440 pruebas), JaCoCo, SonarCloud con Quality Gate, GitHub Actions |
| API | Contrato OpenAPI (48 rutas) generado desde el código y verificado por pruebas |

## Qué hace

- Registro e inicio de sesión con roles; un mismo usuario puede ser huésped y anfitrión.
- Publicaciones con disponibilidad, servicios adicionales, reglas y políticas de cancelación.
- Búsqueda con filtros (ciudad, fechas, capacidad, tipo, precio, servicios), insensible a tildes.
- Cotización con desglose, reserva inmediata o por aprobación del anfitrión, cancelación y pago.
- Notificaciones, reseñas posteriores a la estancia y panel de administración con auditoría.
- Dashboard de indicadores y reportes exportables a PDF y Excel.

## Decisiones de ingeniería

- **Las reglas críticas viven en la base de datos.** Las reservas que se cruzan en un mismo alojamiento las rechaza una restricción `EXCLUDE` de PostgreSQL, además de la validación del servicio. Los reintentos de una reserva son idempotentes.
- **Esquema versionado.** Flyway es el dueño del esquema (`V1` a `V5`) e Hibernate solo valida (`ddl-auto=validate`).
- **Contrato de API verificado.** Una prueba falla si `docs/api/openapi.yaml` queda desactualizado, y otra valida las respuestas reales contra ese contrato.
- **Revisión obligatoria.** La rama `main` está protegida: todo entra por pull request con CI en verde, Quality Gate de SonarCloud y una aprobación de otro integrante.
- Las decisiones de arquitectura están en [docs/arquitectura/adr](docs/arquitectura/adr/).

## Cómo levantarlo

Requisitos: Java 25, Docker Desktop y Git.

```bash
git clone https://github.com/JustinNarvaez/marketplace-alojamientos.git
cd marketplace-alojamientos
docker compose up -d
./mvnw spring-boot:run
```

La aplicación queda en <http://localhost:8080> y la base de datos en el puerto `5433`.

Para cargar datos de prueba (con la app arrancada al menos una vez):

```bash
docker exec -i marketplace-db psql -U marketplace -d marketplace -v ON_ERROR_STOP=1 < scripts/datos-prueba.sql
```

Cuentas de prueba, solo para desarrollo local. Todas usan la clave `Prueba123`:

| Correo | Rol |
|---|---|
| `admin@prueba.com` | Administrador |
| `anfitrion@prueba.com` | Anfitrión |
| `huesped@prueba.com` | Huésped |

Los pagos con Stripe necesitan las variables `STRIPE_SECRET_KEY`, `STRIPE_PUBLIC_KEY` y `STRIPE_WEBHOOK_SECRET` (claves de prueba). Sin ellas la app arranca igual, pero el pago falla.

Más detalle en [docs/desarrollo/entorno-local.md](docs/desarrollo/entorno-local.md).

### Pruebas

```bash
./mvnw clean verify
```

Compila el frontend, levanta las pruebas contra PostgreSQL y genera el reporte de cobertura. Necesita la base de datos del `docker compose` arriba.

### Frontend en modo desarrollo

```bash
cd frontend
npm install
npm run dev
```

Se abre en <http://localhost:5173> y reenvía `/api` al backend en el puerto 8080.

## Documentación

| Qué buscas | Dónde está |
|---|---|
| Entorno local paso a paso | [docs/desarrollo/entorno-local.md](docs/desarrollo/entorno-local.md) |
| Modelo de datos (4 módulos) | [docs/modelo/diagramas](docs/modelo/diagramas/) |
| Decisiones de arquitectura | [docs/arquitectura/adr](docs/arquitectura/adr/) |
| Contrato de la API | [docs/api/openapi.yaml](docs/api/openapi.yaml) |

## Equipo

Proyecto final de Ingeniería de Software 1, Universidad El Bosque (2026-2). Equipo de tres personas:

- **Dayana Serrano**: Product Owner.
- **Justin Narváez**: Scrum Master y desarrollador. Configuró el repositorio, la infraestructura de CI y calidad, el modelo de datos con Flyway y el flujo de reservas.
- **Juan Diego Mateus Ortega**: desarrollador.

Inversiones LR es una empresa ficticia usada como caso de estudio. Parte del código se desarrolló con asistencia de IA (Claude Code), con revisión humana y pruebas automatizadas.

## Licencia

[MIT](LICENSE)

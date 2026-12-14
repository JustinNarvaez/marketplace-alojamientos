# 🏡 Marketplace de Alojamientos

Plataforma web tipo marketplace para **Inversiones LR**: los anfitriones publican alojamientos, los huéspedes buscan, cotizan, reservan y pagan en línea, y un administrador modera el contenido y sigue los indicadores del negocio.

![Java 25](https://img.shields.io/badge/Java-25-ED8B00?logo=openjdk&logoColor=white)
![Spring Boot 4](https://img.shields.io/badge/Spring_Boot-4.1-6DB33F?logo=springboot&logoColor=white)
![React 19](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)
![PostgreSQL 18](https://img.shields.io/badge/PostgreSQL-18-336791?logo=postgresql&logoColor=white)
![CI](https://github.com/JustinNarvaez/marketplace-alojamientos/actions/workflows/ci.yml/badge.svg)
[![Quality Gate](https://sonarcloud.io/api/project_badges/measure?project=JustinNarvaez_marketplace-alojamientos&metric=alert_status)](https://sonarcloud.io/project/overview?id=JustinNarvaez_marketplace-alojamientos)

> Proyecto de **Ingeniería de Software 1** · Universidad El Bosque · 2026-2. Inversiones LR es una empresa ficticia usada como caso de estudio.

> **English summary:** full-stack lodging marketplace (Java 25, Spring Boot 4, PostgreSQL 18, React/TypeScript) built by a team of three for a university software engineering course. It has CI on GitHub Actions, a SonarCloud quality gate and 440 automated tests.

---

## Qué hace

| Rol | Puede |
|---|---|
| **Visitante** | Buscar alojamientos con filtros, ver el detalle y cotizar sin iniciar sesión |
| **Huésped** | Reservar (inmediata o por aprobación), pagar con Stripe en modo pruebas, cancelar según la política, dejar reseñas y ver su historial |
| **Anfitrión** | Publicar y editar alojamientos, gestionar el calendario de disponibilidad, definir servicios adicionales y política de cancelación, y aprobar solicitudes |
| **Administrador** | Bloquear publicaciones, restringir usuarios, ocultar reseñas, consultar la auditoría, ver el dashboard de indicadores y exportar reportes a PDF o Excel |

Puntos técnicos destacados:

- **Cotización transparente** con desglose de noches, limpieza, tarifa de servicio y descuentos, calculada con `BigDecimal`. Los valores se congelan al reservar.
- **Reservas idempotentes**: reintentar la misma solicitud no crea reservas duplicadas.
- **Disponibilidad sin choques**: los periodos reservados se bloquean automáticamente en el calendario del anfitrión, y una restricción `EXCLUDE` de PostgreSQL impide a nivel de base de datos que dos reservas se crucen en el mismo alojamiento.
- **Pagos simulados con Stripe** (modo pruebas), con registro de transacciones y reembolsos.
- **Seguridad sin estado** con JWT, reglas por rol en Spring Security y contraseñas con BCrypt.
- **Trazabilidad**: logs estructurados en JSON con un identificador por petición y auditoría de eventos de negocio.

## Arquitectura

```
Navegador ──► React + TypeScript + MUI (Vite)
                 │  /api (REST, JWT)
                 ▼
          Spring Boot 4 (Java 25)
          controller → service → repository (JPA)
                 │
                 ▼
          PostgreSQL 18  ◄── Flyway gobierna el esquema
```

- El frontend se compila dentro del build de Maven y se sirve desde el mismo jar: **un solo artefacto desplegable** ([ADR 0001](docs/arquitectura/adr/0001-stack-y-empaquetado-del-frontend.md)).
- La API se documenta con un contrato **OpenAPI** ([ADR 0002](docs/arquitectura/adr/0002-contrato-openapi.md), [`docs/api/openapi.yaml`](docs/api/openapi.yaml)).
- **Flyway** es el dueño del esquema y Hibernate solo valida (`ddl-auto=validate`).

## Stack

| Capa | Tecnologías |
|---|---|
| Backend | Java 25, Spring Boot 4.1 (Web MVC, Data JPA, Security, Validation), JJWT, springdoc-openapi |
| Frontend | React 19, TypeScript, Vite, MUI, React Router, Stripe.js |
| Datos | PostgreSQL 18, Flyway |
| Reportes | Apache POI (Excel), OpenPDF (PDF) |
| Calidad | JUnit, GitHub Actions, SonarQube Cloud |
| Entorno | Docker Compose, Maven Wrapper |

## Cómo levantarlo

Requisitos: **Java 25**, **Docker Desktop** y **Git**. Node no hace falta: Maven lo descarga.

```bash
git clone https://github.com/JustinNarvaez/marketplace-alojamientos.git
cd marketplace-alojamientos
docker compose up -d          # PostgreSQL en el puerto 5433
./mvnw spring-boot:run        # compila backend y frontend
```

La aplicación queda en **http://localhost:8080**.

Para cargar usuarios y alojamientos de prueba (después del primer arranque, cuando Flyway ya creó las tablas):

```bash
docker exec -i marketplace-db psql -U marketplace -d marketplace -v ON_ERROR_STOP=1 < scripts/datos-prueba.sql
```

Las cuentas de prueba están al inicio de [`scripts/datos-prueba.sql`](scripts/datos-prueba.sql). Son solo para desarrollo local.

Para desarrollar el frontend con recarga instantánea: `cd frontend && npm install && npm run dev` (Vite reenvía `/api` al backend en el 8080).

Guía completa, problemas frecuentes y flujo de trabajo: [docs/desarrollo/entorno-local.md](docs/desarrollo/entorno-local.md).

## Pruebas

```bash
./mvnw clean verify
```

Ejecuta las **440 pruebas** unitarias y de integración del backend contra PostgreSQL, con cobertura de JaCoCo. Una de ellas falla si `docs/api/openapi.yaml` queda desactualizado, y otras validan las respuestas reales contra ese contrato. El mismo comando corre en **GitHub Actions** en cada pull request, seguido del análisis estático en **SonarQube Cloud** con Quality Gate obligatorio. Los planes de prueba por sprint están en Jira.

## Cómo trabajamos

- **Scrum** en Jira: épicas por requisito, historias con criterios de aceptación y planes de prueba por sprint.
- Rama `main` protegida: todo entra por **pull request** con una aprobación y CI en verde.
- Ramas `feature/scrum-NN-descripcion` y commits con prefijo (`feat:`, `fix:`, `docs:`, `chore:`) y la historia de Jira.
- Las decisiones de arquitectura se registran como **ADR** en [`docs/arquitectura/adr/`](docs/arquitectura/adr/).

## Documentación

| Qué buscas | Dónde está |
|---|---|
| Montar el entorno paso a paso | [docs/desarrollo/entorno-local.md](docs/desarrollo/entorno-local.md) |
| Contrato de la API | [docs/api/openapi.yaml](docs/api/openapi.yaml) |
| Modelo de datos | [docs/modelo/diagramas/](docs/modelo/diagramas/) |
| Decisiones de arquitectura | [docs/arquitectura/adr/](docs/arquitectura/adr/) |

## Equipo

- **Dayana Serrano**: Product Owner.
- **Justin Narvaez**: Scrum Master y desarrollador. Configuró el repositorio, la infraestructura de CI y calidad, el modelo de datos con Flyway y el flujo de reservas.
- **Juan Diego Mateus**: desarrollador.

Parte del código se desarrolló con asistencia de IA (Claude Code), con revisión humana y pruebas automatizadas.

## Licencia

[MIT](LICENSE)

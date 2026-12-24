# Etapa 1: compila el frontend y el backend en un solo jar (ADR 0001).
# Las pruebas ya corren en CI contra PostgreSQL; aqui no hay base de datos.
FROM eclipse-temurin:25-jdk AS build
WORKDIR /app
# El Node que descarga Maven necesita libatomic y esta imagen no la trae.
RUN apt-get update && apt-get install -y --no-install-recommends libatomic1 && rm -rf /var/lib/apt/lists/*
COPY . .
RUN chmod +x mvnw && ./mvnw --batch-mode -DskipTests clean package

# Etapa 2: imagen liviana solo para ejecutar.
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
RUN useradd --system app
USER app
EXPOSE 8080
# PORT lo asigna el proveedor; MaxRAMPercentage ajusta el heap a instancias pequenas.
CMD ["sh", "-c", "exec java -XX:MaxRAMPercentage=65 -Dserver.port=${PORT:-8080} -jar app.jar"]

# Etapa 1: compilar el proyecto con Maven
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /src
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests

# Etapa 2: imagen liviana para correr el sistema
FROM eclipse-temurin:17-jre
RUN apt-get update \
    && apt-get install -y --no-install-recommends mysql-client \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=build /src/target/transporte-publico.jar .
COPY database/transporte_db.sql .
COPY docker-entrypoint.sh .
RUN chmod +x docker-entrypoint.sh

ENV TZ=America/Panama
EXPOSE 8080
CMD ["./docker-entrypoint.sh"]

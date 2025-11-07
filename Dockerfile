# Dockerfile
# syntax=docker/dockerfile:1

############################
# ---- Build stage ----
############################
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app

# Copy only pom first to leverage Docker layer caching
COPY pom.xml .

# Pre-fetch dependencies (no BuildKit flags used)
RUN mvn -B -q -DskipTests dependency:go-offline

# Copy source and build the jar
COPY src ./src
RUN mvn -B -DskipTests package

############################
# ---- Runtime stage ----
############################
FROM eclipse-temurin:17-jre
WORKDIR /app

# Create non-root user
RUN useradd -m spring && chown -R spring:spring /app
USER spring

# Copy the fat jar from the build stage
COPY --from=build /app/target/*.jar /app/app.jar

# App configuration (adjust if needed)
ENV JVM_OPTS="-Xms256m -Xmx512m" \
    SPRING_PROFILES_ACTIVE=docker \
    SERVER_PORT=8085

EXPOSE 8085

ENTRYPOINT ["sh","-c","exec java $JVM_OPTS -jar /app/app.jar"]



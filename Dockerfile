FROM maven:3.9-eclipse-temurin-21-alpine AS build
WORKDIR /build

COPY pom.xml .
COPY src ./src

# Uses BuildKit cache mount to persist Maven dependencies across builds
RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -q -DskipTests \
    -Dmaven.artifact.threads=1 \
    -Daether.connector.http.retryHandler.count=5 \
    -Daether.transport.http.userAgent="Maven-CI-Build" \
    package

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

RUN addgroup -S app && adduser -S app -G app
COPY --from=build /build/target/*.jar app.jar

USER app
EXPOSE 8080

ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75"
ENTRYPOINT ["java", "-jar", "app.jar"]

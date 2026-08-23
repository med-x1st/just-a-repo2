FROM eclipse-temurin:17-jdk-alpine AS deps
WORKDIR /build
COPY .mvn/ .mvn/
COPY pom.xml mvnw ./

RUN ./mvnw dependency:go-offline -B

FROM deps AS tester
COPY src/ src/
RUN ./mvnw test

FROM tester AS builder
RUN ./mvnw clean package -DskipTests


FROM eclipse-temurin:17-jre-alpine AS runner
RUN addgroup -S spring && adduser -S spring -G spring
WORKDIR /app
RUN chown -R spring:spring /app
COPY --chown=spring:spring --from=builder /build/target/*.jar app.jar
USER spring:spring
ENTRYPOINT ["java", "-jar", "app.jar"]





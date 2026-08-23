FROM eclipse-temurin:17-jdk-alpine AS deps
WORKDIR /build
COPY .mvn/ .mvn/
COPY pom.xml mvnw ./
RUN chmod +x ./mvnw && ./mvnw dependency:go-offline -B

FROM deps AS tester-and-builder
COPY src/ /src
RUN ./mvnw package


FROM eclipse-temurin:17-jre-alpine AS runner
WORKDIR /app
RUN addgroup -S spring && adduser -S spring -G spring
COPY --chown=spring:spring --from=tester-and-builder /build/target/*.jar app.jar
USER spring:spring
ENTRYPOINT ["java", "-jar", "app.jar"]





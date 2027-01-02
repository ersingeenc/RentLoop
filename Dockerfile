FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /workspace
COPY backend/pom.xml ./pom.xml
COPY backend/src ./src
RUN mvn -B -DskipTests clean package

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /workspace/target/*.jar /app/rentloop.jar
ENV SERVER_PORT=10000
EXPOSE 10000
ENTRYPOINT ["java", "-jar", "/app/rentloop.jar"]

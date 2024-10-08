FROM openjdk:17-jdk-slim-buster
EXPOSE 8080
WORKDIR /app
COPY target/demo-0.0.1-SNAPSHOT.jar app.jar
COPY middleware-javaagent-1.6.0.jar mw.jar
ENV MW_API_KEY="evaddjfmazsdz8qip2cxva99muxv30wq6g6c"
ENV MW_AGENT_SERVICE="172.17.0.1"
CMD ["java", "-javaagent:mw.jar", "-Dotel.service.name=JAVA_APM_SERVICE", "-Dotel.resource.attributes=project.name=HELLO_SPRING", "-jar", "app.jar"]

MW_API_KEY=evaddjfmazsdz8qip2cxva99muxv30wq6g6c \
OTEL_JAVAAGENT_DEBUG=true \
java -javaagent:./middleware-javaagent-1.6.0.jar \
    -Dotel.service.name=HTTP-SPRING-SERVICE \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT\
    -jar target/demo-0.0.1-SNAPSHOT.jar

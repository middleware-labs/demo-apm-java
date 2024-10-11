MW_API_KEY=evaddjfmazsdz8qip2cxva99muxv30wq6g6c \
MW_ENABLE_GZIP=true \
MW_TARGET=https://plo4e.middleware.io:443 \
MW_SERVICE_NAME=HTTP-SPRING-SERVICE \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=HTTP-SPRING-SERVICE \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT \
    -jar target/demo-0.0.1-SNAPSHOT.jar

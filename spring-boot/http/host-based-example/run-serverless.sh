MW_API_KEY=evaddjfmazsdz8qip2cxva99muxv30wq6g6c \
MW_ENABLE_GZIP=true \
MW_TARGET=https://plo4e.middleware.io:4317 \
MW_SERVICE_NAME=HTTP-SPTING-SERVICE \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT \
    -jar target/demo-0.0.1-SNAPSHOT.jar

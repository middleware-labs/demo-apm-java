MW_API_KEY=evaddjfmazsdz8qip2cxva99muxv30wq6g6c \
MW_ENABLE_GZIP=true \
# MW_TARGET=https://loljava.free.beeceptor.com \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=HTTP-SPRING-SERVICE \
    -Dotel.resource.attributes=project.name=HTTP-APM-DIST-TRACING-PROJECT \
    -jar build/libs/demo-distributed-tracing-0.0.1-SNAPSHOT.jar

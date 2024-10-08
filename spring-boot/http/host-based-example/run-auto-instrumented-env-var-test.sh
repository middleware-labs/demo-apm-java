MW_API_KEY=evaddjfmazsdz8qip2cxva99muxv30wq6g6c \
MW_APM_COLLECT_LOGS=true \
MW_APM_COLLECT_METRICS=false \
MW_APM_COLLECT_TRACES=false \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=HTTP-SPRING-SERVICE \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT\
    -jar target/demo-0.0.1-SNAPSHOT.jar

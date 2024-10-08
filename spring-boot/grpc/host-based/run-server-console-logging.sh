OTEL_TRACES_EXPORTER=logging \
OTEL_METRICS_EXPORTER=logging \
OTEL_LOGS_EXPORTER=logging \
OTEL_EXPORTER_LOGGING_PREFIX="OTEL DEBUG: " \
OTEL_TRACES_SAMPLER=always_on \
MW_API_KEY=evaddjfmazsdz8qip2cxva99muxv30wq6g6c \
MW_APM_COLLECT_PROFILING=false \
OTEL_LOG_LEVEL=DEBUG \
java -javaagent:./middleware-javaagent-1.6.0.jar \
    -Dotel.service.name=GRPC-SERVER-SERVICE \
    -Dotel.resource.attributes=project.name=GRPC-APM-PROJECT \
    -cp target/book-grpc-app-1.0-SNAPSHOT.jar com.example.grpc.book.BookServer

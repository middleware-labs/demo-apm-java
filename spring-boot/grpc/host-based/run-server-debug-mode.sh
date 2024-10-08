MW_API_KEY=evaddjfmazsdz8qip2cxva99muxv30wq6g6c \
MW_APM_COLLECT_PROFILING=false \
OTEL_LOG_LEVEL=DEBUG \
OTEL_JAVAAGENT_DEBUG=true \
java -javaagent:./middleware-javaagent-1.6.0.jar \
    -Dotel.service.name=GRPC-SERVER-SERVICE \
    -Dotel.resource.attributes=project.name=GRPC-APM-PROJECT \
    -cp target/book-grpc-app-1.0-SNAPSHOT.jar com.example.grpc.book.BookServer

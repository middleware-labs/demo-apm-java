OTEL_TRACES_EXPORTER=logging \
OTEL_METRICS_EXPORTER=logging \
OTEL_LOGS_EXPORTER=logging \
OTEL_EXPORTER_LOGGING_PREFIX="OTEL DEBUG: " \
OTEL_TRACES_SAMPLER=always_on \
MW_API_KEY=<YOUR_API_KEY> \
MW_APM_COLLECT_PROFILING=false \
OTEL_LOG_LEVEL=DEBUG \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=HTTP-SPRING-SERVICE \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT\
    -jar target/demo-0.0.1-SNAPSHOT.jar

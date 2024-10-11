MW_API_KEY=<YOUR_MW_API_KEY> \
MW_APM_COLLECT_LOGS=true \
MW_APM_COLLECT_METRICS=false \
MW_APM_COLLECT_TRACES=false \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=<YOUR_SERVICE_NAME> \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT\
    -jar target/demo-0.0.1-SNAPSHOT.jar

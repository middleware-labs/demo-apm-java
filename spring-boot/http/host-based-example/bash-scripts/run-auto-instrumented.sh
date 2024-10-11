MW_API_KEY=<MW_API_KEY> \
MW_ENABLE_GZIP=true \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=HTTP-SPRING-SERVICE \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT \
    -jar target/demo-0.0.1-SNAPSHOT.jar

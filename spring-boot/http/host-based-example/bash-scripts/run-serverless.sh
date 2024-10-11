MW_API_KEY=<YOUR_MW_API_KEY>\
MW_TARGET=https://{YOUR_MW_TENET_ID}.middleware.io:4317 \
MW_SERVICE_NAME=<YOUR_SERVICE_NAME> \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.resource.attributes=project.name=<YOUR_PROJECT_NAME> \
    -jar target/demo-0.0.1-SNAPSHOT.jar

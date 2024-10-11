# HTTP Spring Boot demo

This is a simple spring boot application. It contains the following API endpoints.

1. `POST /api/books`: Creates a new book entry with the provided title, author, and ISBN.

2. `GET /api/books/1`: Retrieves details of the book with ID 1.

3. `GET /api/books`: Fetches a list of all books.

4. `PUT /api/books/1`: Updates the book with ID 1 using the provided title, author, and ISBN.

5. `DELETE /api/books/1`: Deletes the book with ID 1.

To build this project run:
```commandline
mvn clean install
```
This would create a jar file for the project in the `./target` directory. 

## Bash Scripts

There are a few bash scripts to test various cases. You can find those `./bash-scripts` directory.

Note: You will need the `middleware-javaagent.jar` file
To download it : [Github Release](https://github.com/middleware-labs/opentelemetry-java-instrumentation/releases)

### 1. Simply run the Java Spring project:
```commandline
java -jar target/demo-0.0.1-SNAPSHOT.jar
```
or run the `bash-scriptes/run.sh` file:

```commandline
bash bash-scripts/run.sh
```
### 2. Run this project with Auto Instrumentation

```commandline
MW_API_KEY=<YOUR_MW_API_KEY> \
MW_ENABLE_GZIP=true \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=<YOUR_SERVICE_NAME> \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT \
    -jar target/demo-0.0.1-SNAPSHOT.jar
```

or 

### 3. Control feature flags for the collection of Telemetry Data

```commandline
MW_API_KEY=<YOUR_MW_API_KEY> \
MW_APM_COLLECT_LOGS=true \
MW_APM_COLLECT_METRICS=false \
MW_APM_COLLECT_TRACES=false \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=<YOUR_SERVICE_NAME> \
    -Dotel.resource.attributes=project.name=HTTP-APM-PROJECT\
    -jar target/demo-0.0.1-SNAPSHOT.jar

```
These variables `MW_APM_COLLECT_LOGS`, `MW_APM_COLLECT_METRICS`, `MW_APM_COLLECT_TRACES` default to `true`.
You can explicitly turn off them by providing them as env variables.

### 4. Console logging mode.
You can also export all the telemetry data to console.
```commandline
OTEL_TRACES_EXPORTER=logging \
OTEL_METRICS_EXPORTER=logging \
OTEL_LOGS_EXPORTER=logging \
OTEL_EXPORTER_LOGGING_PREFIX="OTEL DEBUG: " \
OTEL_TRACES_SAMPLER=always_on \
MW_API_KEY=<YOUR_MW_API_KEY> \
MW_APM_COLLECT_PROFILING=false \
OTEL_LOG_LEVEL=DEBUG \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.service.name=<YOUR_SERVICE_NAME> \
    -Dotel.resource.attributes=project.name=<YOUR_PROJECT_NAME>\
    -jar target/demo-0.0.1-SNAPSHOT.jar
```
### 5. Debug Mode
You can also switch on the debug mode to see all the debug level logs for trouble shooting.
```commandline
MW_API_KEY=<YOUR_MW_API_KEY>\
OTEL_JAVAAGENT_DEBUG=true \
java -javaagent:./middleware-javaagent-1.6.0.jar \
    -Dotel.service.name=<YOUR_SERVICE_NAME> \
    -Dotel.resource.attributes=project.name=<YOUR_PROJECT_NAME>\
    -jar target/demo-0.0.1-SNAPSHOT.jar
```

### 6. Run curl requests to this demo project
To run curl requests against this API Server:

```commandline
curl -X POST http://localhost:8080/api/books \
  -H "Content-Type: application/json" \
  -d '{"title":"The Great Gatsby","author":"F. Scott Fitzgerald","isbn":"9780743273565"}' | jq

curl http://localhost:8080/api/books/1 | jq

curl http://localhost:8080/api/books | jq

curl -X PUT http://localhost:8080/api/books/1 \
  -H "Content-Type: application/json" \
  -d '{"title":"Updated Title","author":"Updated Author","isbn":"1234567890"}' | jq


curl DELETE http://localhost:8080/api/books/1 | jq
```

Note: [jq](https://github.com/jqlang/jq) is just a formatter, which can beautifies the response. It's totally optional.  

### 7. Serverless mode
To run in serverless mode i.e. without `mw-agent`, you need to give two env variables.
`MW_TARGET` and `MW_SERVICE_NAME`.
```commandline
MW_API_KEY=<YOUR_MW_API_KEY>\
MW_TARGET=https://{YOUR_MW_TENET_ID}.middleware.io:4317 \
MW_SERVICE_NAME=<YOUR_SERVICE_NAME> \
java -javaagent:./middleware-javaagent.jar \
    -Dotel.resource.attributes=project.name=<YOUR_PROJECT_NAME> \
    -jar target/demo-0.0.1-SNAPSHOT.jar
```

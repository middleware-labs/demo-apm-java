curl -X POST http://localhost:8080/api/books \
  -H "Content-Type: application/json" \
  -d '{"title":"The Great Gatsby","author":"F. Scott Fitzgerald","isbn":"9780743273565"}' | jq

curl http://localhost:8080/api/books/1 | jq

curl http://localhost:8080/api/books | jq

curl -X PUT http://localhost:8080/api/books/1 \
  -H "Content-Type: application/json" \
  -d '{"title":"Updated Title","author":"Updated Author","isbn":"1234567890"}' | jq


curl DELETE http://localhost:8080/api/books/1 | jq

#!/bin/bash

# Comprehensive Test Script for Course API
# Tests all endpoints including error scenarios

# BASE_URL="http://localhost:8080/courses"
BASE_URL="https://your-lambda-url.amazonaws.com/courses"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Course API Comprehensive Test Script ===${NC}"
echo -e "${YELLOW}Testing URL: $BASE_URL${NC}"
echo ""

# Function to print section headers
print_section() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
}

# Function to print test descriptions
print_test() {
    echo -e "${YELLOW}→ $1${NC}"
}

# Function to print expected errors
print_error_expected() {
    echo -e "${RED}   Expected Error: $1${NC}"
}

# Function to print success
print_success() {
    echo -e "${GREEN}   ✓ $1${NC}"
}

# Function to pause between tests
pause_test() {
    echo "   Press Enter to continue..."
    read
}

print_section "1. BASIC CRUD OPERATIONS (Working Endpoints)"

print_test "Creating first course - Java Programming"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":1,"name":"Java Programming Fundamentals","price":299.99}' | jq
echo ""

print_test "Creating second course - Spring Boot"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":2,"name":"Spring Boot Masterclass","price":399.99}' | jq
echo ""

print_test "Creating third course - Web Development"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":3,"name":"Full Stack Web Development","price":599.99}' | jq
echo ""

print_test "Creating fourth course - Database Design"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":4,"name":"Database Design and SQL","price":249.99}' | jq
echo ""

print_test "Creating fifth course - with zero price (for division test)"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":5,"name":"Free Course","price":0.0}' | jq
echo ""

print_test "Getting course by ID (should work)"
curl $BASE_URL/1 | jq
echo ""

print_test "Getting all courses"
curl $BASE_URL | jq
echo ""

print_test "Updating course"
curl -X PUT $BASE_URL/1 \
  -H "Content-Type: application/json" \
  -d '{"id":1,"name":"Advanced Java Programming","price":349.99}' | jq
echo ""

print_section "2. ERROR SCENARIOS AND EDGE CASES"

print_test "Test 1: Get non-existent course"
print_error_expected "HTTP 404 - Course not found"
curl -w "HTTP Status: %{http_code}\n" $BASE_URL/999 | jq
echo ""

print_test "Test 2: Update non-existent course"
print_error_expected "HTTP 404 - Course not found"
curl -w "HTTP Status: %{http_code}\n" -X PUT $BASE_URL/999 \
  -H "Content-Type: application/json" \
  -d '{"id":999,"name":"Non-existent Course","price":199.99}' | jq
echo ""

print_test "Test 3: Delete non-existent course"
print_error_expected "HTTP 404 - Course not found"
curl -w "HTTP Status: %{http_code}\n" -X DELETE $BASE_URL/999 | jq
echo ""

print_test "Test 4: Create course with invalid JSON"
print_error_expected "HTTP 400 - Bad Request"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":6,"name":"Invalid JSON","price":}' | jq
echo ""

print_test "Test 5: Create course with missing required fields"
print_error_expected "Potential validation error"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":7}' | jq
echo ""

print_test "Test 6: Create course with negative price"
print_error_expected "Should accept negative price (no validation shown)"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":6,"name":"Negative Price Course","price":-99.99}' | jq
echo ""

print_test "Test 7: Create course with null name"
print_error_expected "Potential null pointer exception"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":8,"name":null,"price":199.99}' | jq
echo ""

print_test "Test 8: Create course with very long name"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":9,"name":"This is a very long course name that might cause issues with database storage or display rendering and could potentially break the system if not handled properly","price":199.99}' | jq
echo ""

print_test "Test 9: Create course with duplicate ID"
print_error_expected "Potential duplicate key error"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":1,"name":"Duplicate ID Course","price":199.99}' | jq
echo ""

print_test "Test 10: Update with mismatched ID in path vs body"
print_error_expected "ID mismatch - path ID vs body ID"
curl -w "HTTP Status: %{http_code}\n" -X PUT $BASE_URL/2 \
  -H "Content-Type: application/json" \
  -d '{"id":999,"name":"Mismatched ID","price":199.99}' | jq
echo ""

print_section "3. EDGE CASE ID TESTING"

print_test "Test with very large ID"
curl -w "HTTP Status: %{http_code}\n" $BASE_URL/2147483647 | jq
echo ""

print_test "Test with negative ID"
curl -w "HTTP Status: %{http_code}\n" $BASE_URL/-1 | jq
echo ""

print_test "Test with zero ID"
curl -w "HTTP Status: %{http_code}\n" $BASE_URL/0 | jq
echo ""

print_test "Test with non-numeric ID"
print_error_expected "HTTP 400 - Invalid path parameter"
curl -w "HTTP Status: %{http_code}\n" $BASE_URL/abc | jq
echo ""

print_section "4. CONTENT TYPE AND HEADER TESTING"

print_test "POST without Content-Type header"
print_error_expected "HTTP 415 - Unsupported Media Type"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -d '{"id":10,"name":"No Content Type","price":199.99}' | jq
echo ""

print_test "POST with wrong Content-Type"
print_error_expected "HTTP 415 - Unsupported Media Type"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: text/plain" \
  -d '{"id":11,"name":"Wrong Content Type","price":199.99}' | jq
echo ""

print_test "PUT without Content-Type header"
print_error_expected "HTTP 415 - Unsupported Media Type"
curl -w "HTTP Status: %{http_code}\n" -X PUT $BASE_URL/1 \
  -d '{"id":1,"name":"No Content Type Update","price":199.99}' | jq
echo ""

print_section "5. SUCCESSFUL DELETION TESTING"

print_test "Delete existing course"
curl -w "HTTP Status: %{http_code}\n" -X DELETE $BASE_URL/3 | jq
echo ""

print_test "Verify course was deleted"
print_error_expected "HTTP 404 - Course no longer exists"
curl -w "HTTP Status: %{http_code}\n" $BASE_URL/3 | jq
echo ""

print_test "Try to delete the same course again"
print_error_expected "HTTP 404 - Course already deleted"
curl -w "HTTP Status: %{http_code}\n" -X DELETE $BASE_URL/3 | jq
echo ""

print_section "6. PRICE VALIDATION TESTING"

print_test "Create course with extreme price values"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":12,"name":"Extreme Price Course","price":999999999.99}' | jq
echo ""

print_test "Create course with price having many decimal places"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":13,"name":"Precision Price Course","price":199.999999}' | jq
echo ""

print_test "Create course with price as string (should fail)"
print_error_expected "JSON parsing error"
curl -w "HTTP Status: %{http_code}\n" -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"id":14,"name":"String Price Course","price":"199.99"}' | jq
echo ""

print_section "7. FINAL STATE CHECK"

print_test "Check remaining courses after all tests"
curl $BASE_URL | jq
echo ""

print_test "Count total courses"
curl -s $BASE_URL | jq 'length'
echo ""

print_section "8. PERFORMANCE TESTING (Basic)"

print_test "Rapid fire GET requests (10 requests)"
for i in {1..10}; do
    curl -s $BASE_URL/1 > /dev/null
    echo -n "."
done
echo ""
print_success "Completed 10 rapid GET requests"

print_test "Create multiple courses quickly"
for i in {20..25}; do
    curl -s -X POST $BASE_URL \
      -H "Content-Type: application/json" \
      -d "{\"id\":$i,\"name\":\"Bulk Course $i\",\"price\":$((i * 10)).99}" > /dev/null
    echo -n "."
done
echo ""
print_success "Created 6 courses in bulk"

print_section "TEST SUMMARY"
echo -e "${GREEN}✓ Basic CRUD operations tested${NC}"
echo -e "${YELLOW}! Edge cases and error scenarios tested${NC}"
echo -e "${BLUE}📝 Check server logs for detailed error traces${NC}"
echo ""
echo -e "${YELLOW}Common scenarios tested:${NC}"
echo "  • Valid CRUD operations"
echo "  • Non-existent resource access (404 errors)"
echo "  • Invalid JSON payloads"
echo "  • Missing required fields"
echo "  • Invalid Content-Type headers"
echo "  • Edge case ID values (negative, zero, very large)"
echo "  • Price validation edge cases"
echo "  • Duplicate ID creation"
echo "  • Rapid fire requests"
echo ""
echo -e "${BLUE}=== Course API Test Complete ===${NC}"

# Optional: Clean up test data
read -p "Do you want to clean up test data? (y/n): " cleanup
if [[ $cleanup == "y" || $cleanup == "Y" ]]; then
    print_section "CLEANUP"
    echo "Attempting to delete all test courses..."
    for i in {1..25}; do
        curl -s -X DELETE $BASE_URL/$i > /dev/null
        echo -n "."
    done
    echo ""
    print_success "Cleanup attempted for all test courses"
fi

#!/bin/bash

# Comprehensive Test Script for Book API
# Tests all endpoints including error-prone ones

BASE_URL="http://localhost:8080/api/books"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Book API Comprehensive Test Script ===${NC}"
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

print_test "Creating first book"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"title":"The Great Gatsby","author":"F. Scott Fitzgerald","isbn":"9780743273565"}' | jq
echo ""

print_test "Creating second book"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"title":"To Kill a Mockingbird","author":"Harper Lee","isbn":"978-0-06-112008-4"}' | jq
echo ""

print_test "Creating third book with empty title (for division by zero test)"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"title":"","author":"Empty Title Author","isbn":"000-0-00-000000-0"}' | jq
echo ""

print_test "Creating fourth book with short author name (for array bounds test)"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"title":"Short Author Book","author":"Al","isbn":"123-4-56-789012-3"}' | jq
echo ""

print_test "Getting book by ID (should work)"
curl $BASE_URL/1 | jq
echo ""

print_test "Getting all books"
curl $BASE_URL | jq
echo ""

print_test "Updating book"
curl -X PUT $BASE_URL/1 \
  -H "Content-Type: application/json" \
  -d '{"title":"The Great Gatsby (Updated)","author":"F. Scott Fitzgerald","isbn":"9780743273565-UPDATED"}' | jq
echo ""

print_section "2. ERROR-PRONE ENDPOINTS TESTING"

print_test "Test 1: Null Pointer Exception - Getting title of non-existent book"
print_error_expected "NullPointerException when book ID 999 doesn't exist"
curl $BASE_URL/999/title | jq
echo ""

print_test "Test 1b: NPE after deleting a book"
print_test "First, delete book ID 1"
curl -X DELETE $BASE_URL/1 | jq
echo ""
print_test "Now try to get title of deleted book"
print_error_expected "NullPointerException - book no longer exists"
curl $BASE_URL/1/title | jq
echo ""

print_test "Test 2: Array Index Out of Bounds - Random author character"
print_error_expected "StringIndexOutOfBoundsException for short author names"
curl $BASE_URL/4/author-char | jq
echo ""
print_test "Test 2b: Try with longer author name (might work sometimes)"
curl $BASE_URL/2/author-char | jq
echo ""

print_test "Test 3: Number Format Exception - Parse ISBN as integer"
print_error_expected "NumberFormatException - ISBN contains hyphens"
curl $BASE_URL/2/isbn-number | jq
echo ""

print_test "Test 4: Division by Zero - Book rating based on title length"
print_error_expected "ArithmeticException - division by zero for empty title"
curl $BASE_URL/3/rating | jq
echo ""
print_test "Test 4b: Try with normal book (should work)"
curl $BASE_URL/2/rating | jq
echo ""

print_test "Test 5: Infinite Loop - Process all books"
print_error_expected "Server timeout or hang - infinite loop"
echo "   WARNING: This may hang your server! Press Ctrl+C if it hangs"
timeout 10s curl $BASE_URL/process-all | jq
echo ""

print_test "Test 6: Class Cast Exception - Books by string ID"
print_error_expected "ClassCastException - incorrect casting"
curl "$BASE_URL/books-by-string-id?ids=2,4" | jq
echo ""

print_test "Test 7: Stack Overflow - Recursive title"
print_error_expected "StackOverflowError - infinite recursion"
echo "   WARNING: This may crash the JVM!"
curl $BASE_URL/2/recursive-title | jq
echo ""

print_test "Test 8: Memory Leak Simulation"
print_error_expected "Potential OutOfMemoryError or performance issues"
curl $BASE_URL/memory-leak | jq
echo ""

print_test "Test 9: Concurrent Modification Exception - Bulk create"
print_error_expected "ConcurrentModificationException"
curl -X POST $BASE_URL/bulk-create-concurrent \
  -H "Content-Type: application/json" \
  -d '[{"title":"Bulk Book 1","author":"Author 1","isbn":"111"},{"title":"Bulk Book 2","author":"Author 2","isbn":"222"}]' | jq
echo ""

print_test "Test 10: Wrong HTTP Status - Clear all books"
print_error_expected "Wrong HTTP status (201 instead of 200/204)"
curl -X DELETE $BASE_URL/clear-all | jq
echo ""

print_section "3. EDGE CASE TESTING"

print_test "Recreate some books for edge case testing"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"title":"1984","author":"George Orwell","isbn":"9780451524935"}' | jq
echo ""

print_test "Test with very large ID"
curl $BASE_URL/999999999/title | jq
echo ""

print_test "Test with negative ID"
curl $BASE_URL/-1/title | jq
echo ""

print_test "Test with zero ID"
curl $BASE_URL/0/title | jq
echo ""

print_test "Test author-char with different book"
curl $BASE_URL/5/author-char | jq
echo ""

print_section "4. FINAL STATE CHECK"

print_test "Check remaining books after all tests"
curl $BASE_URL | jq
echo ""

print_section "5. ADDITIONAL ERROR SCENARIOS"

print_test "Create book with null/missing fields"
curl -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{"title":null,"author":"Test Author","isbn":"123"}' | jq
echo ""

print_test "Try to update non-existent book"
curl -X PUT $BASE_URL/999 \
  -H "Content-Type: application/json" \
  -d '{"title":"Should Not Work","author":"No Author","isbn":"000"}' | jq
echo ""

print_test "Delete non-existent book"
curl -X DELETE $BASE_URL/999 | jq
echo ""

print_section "TEST SUMMARY"
echo -e "${GREEN}✓ Basic CRUD operations tested${NC}"
echo -e "${RED}✗ Error-prone endpoints tested (should show various exceptions)${NC}"
echo -e "${YELLOW}! Some tests may have caused server errors or hangs${NC}"
echo -e "${BLUE}📝 Check server logs for detailed error traces${NC}"
echo ""
echo -e "${YELLOW}Common errors you should see:${NC}"
echo "  • NullPointerException (missing books)"
echo "  • StringIndexOutOfBoundsException (short author names)"
echo "  • NumberFormatException (ISBN parsing)"
echo "  • ArithmeticException (division by zero)"
echo "  • ClassCastException (incorrect casting)"
echo "  • ConcurrentModificationException (concurrent access)"
echo "  • StackOverflowError (infinite recursion)"
echo "  • Server hangs (infinite loops)"
echo ""
echo -e "${BLUE}=== Test Complete ===${NC}"

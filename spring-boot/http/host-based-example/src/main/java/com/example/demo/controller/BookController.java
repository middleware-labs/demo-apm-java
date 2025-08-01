package com.example.demo.controller;

import com.example.demo.model.Book;
import com.example.demo.repository.BookRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Random;

@RestController
@RequestMapping("/api/books")
public class BookController {

    @Autowired
    private BookRepository bookRepository;

    @PostMapping
    public ResponseEntity<Book> createBook(@RequestBody Book book) {
        Book savedBook = bookRepository.save(book);
        return new ResponseEntity<>(savedBook, HttpStatus.CREATED);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Book> getBookById(@PathVariable Long id) {
        Book book = bookRepository.findById(id);
        if (book != null) {
            return new ResponseEntity<>(book, HttpStatus.OK);
        } else {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        }
    }

    @GetMapping
    public ResponseEntity<List<Book>> getAllBooks() {
        Map<Long, Book> bookMap = bookRepository.findAll();
        List<Book> books = new ArrayList<>(bookMap.values());
        return new ResponseEntity<>(books, HttpStatus.OK);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Book> updateBook(@PathVariable Long id, @RequestBody Book book) {
        Book existingBook = bookRepository.findById(id);
        if (existingBook != null) {
            book.setId(id);
            Book updatedBook = bookRepository.save(book);
            return new ResponseEntity<>(updatedBook, HttpStatus.OK);
        } else {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteBook(@PathVariable Long id) {
        Book existingBook = bookRepository.findById(id);
        if (existingBook != null) {
            bookRepository.deleteById(id);
            return new ResponseEntity<>(HttpStatus.NO_CONTENT);
        } else {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        }
    }
    // 1. Null Pointer Exception - doesn't check if book exists
    @GetMapping("/{id}/title")
    public ResponseEntity<String> getBookTitle(@PathVariable Long id) {
        Book book = bookRepository.findById(id);
        if (book != null) {
            // BUG: Will throw NPE if book is null
            String title = book.getTitle().toUpperCase();
            return new ResponseEntity<>(title, HttpStatus.OK);
        } else {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        }
    }

    // 2. Array Index Out of Bounds - tries to access random author character
    @GetMapping("/{id}/author-char")
    public ResponseEntity<String> getRandomAuthorChar(@PathVariable Long id) {
        Book book = bookRepository.findById(id);
        if (book != null && book.getAuthor() != null) {
            Random random = new Random();
            // BUG: Might try to access index beyond string length
            int index = random.nextInt(20); // Assumes author name is always 20+ chars
            char randomChar = book.getAuthor().charAt(index);
            return new ResponseEntity<>(String.valueOf(randomChar), HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    // 3. Number Format Exception - tries to parse ISBN as integer
    @GetMapping("/{id}/isbn-number")
    public ResponseEntity<Integer> getIsbnAsNumber(@PathVariable Long id) {
        Book book = bookRepository.findById(id);
        if (book != null) {
            // BUG: ISBN might contain hyphens or letters, causing NumberFormatException
            Integer isbnNumber = Integer.parseInt(book.getIsbn());
            return new ResponseEntity<>(isbnNumber, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    // 4. Division by Zero - calculates "book rating" based on title length
    @GetMapping("/{id}/rating")
    public ResponseEntity<Double> getBookRating(@PathVariable Long id) {
        Book book = bookRepository.findById(id);
        if (book != null) {
            // BUG: If title is empty, length will be 0, causing division by zero
            double rating = 100.0 / book.getTitle().length();
            return new ResponseEntity<>(rating, HttpStatus.OK);
        }
        return new ResponseEntity<>(HttpStatus.NOT_FOUND);
    }

    // 5. Infinite Loop - "processes" all books but has faulty loop condition
    @GetMapping("/process-all")
    public ResponseEntity<String> processAllBooks() {
        Map<Long, Book> allBooks = bookRepository.findAll();
        int count = 0;
        
        // BUG: Infinite loop - condition never becomes false
        while (count < allBooks.size() + 1) {
            // Some processing...
            if (allBooks.isEmpty()) {
                break; // Safety break, but won't help if there are books
            }
            // BUG: count is never incremented!
        }
        
        return new ResponseEntity<>("Processed " + count + " books", HttpStatus.OK);
    }

    // 6. Class Cast Exception - tries to cast Long ID to String incorrectly
    @GetMapping("/books-by-string-id")
    public ResponseEntity<List<Book>> getBooksByStringId(@RequestParam String ids) {
        String[] idArray = ids.split(",");
        List<Book> result = new ArrayList<>();
        
        for (String idStr : idArray) {
            try {
                Long id = Long.parseLong(idStr);
                // BUG: Unnecessary and incorrect casting
                String stringId = (String) (Object) id; // This will cause ClassCastException
                Book book = bookRepository.findById(Long.parseLong(stringId));
                if (book != null) {
                    result.add(book);
                }
            } catch (NumberFormatException e) {
                // Ignoring parse errors
            }
        }
        
        return new ResponseEntity<>(result, HttpStatus.OK);
    }

    // 7. Stack Overflow - recursive method without proper base case
    @GetMapping("/{id}/recursive-title")
    public ResponseEntity<String> getRecursiveTitle(@PathVariable Long id) {
        String title = buildTitleRecursively(id, 0);
        return new ResponseEntity<>(title, HttpStatus.OK);
    }
    
    private String buildTitleRecursively(Long id, int depth) {
        Book book = bookRepository.findById(id);
        if (book != null && book.getTitle() != null) {
            // BUG: Infinite recursion - base case never reached
            if (depth > 1000) { // This condition is too high and will cause stack overflow
                return book.getTitle();
            }
            return book.getTitle() + " " + buildTitleRecursively(id, depth + 1);
        }
        return "";
    }

    // 8. Memory Leak Simulation - creates large objects and holds references
    @GetMapping("/memory-leak")
    public ResponseEntity<String> simulateMemoryLeak() {
        // BUG: Creating large objects and storing them in static collection
        for (int i = 0; i < 100000; i++) {
            // Creating large strings and keeping references
            StringBuilder sb = new StringBuilder();
            for (int j = 0; j < 1000; j++) {
                sb.append("This is a memory leak simulation ");
            }
            // In a real scenario, these would be stored in a static collection
            // causing memory not to be garbage collected
        }
        return new ResponseEntity<>("Memory leak simulated", HttpStatus.OK);
    }

    // 9. Concurrent Modification Exception - modifies collection while iterating
    @PostMapping("/bulk-create-concurrent")
    public ResponseEntity<String> bulkCreateWithConcurrentError(@RequestBody List<Book> books) {
        Map<Long, Book> existingBooks = bookRepository.findAll();
        
        // BUG: Modifying the map while iterating over it
        for (Map.Entry<Long, Book> entry : existingBooks.entrySet()) {
            // This will cause ConcurrentModificationException
            bookRepository.save(new Book(null, "New Book", "New Author", "123"));
        }
        
        // Save the incoming books
        for (Book book : books) {
            bookRepository.save(book);
        }
        
        return new ResponseEntity<>("Books created", HttpStatus.CREATED);
    }

    // 10. Wrong HTTP Status - returns wrong status codes
    @DeleteMapping("/clear-all")
    public ResponseEntity<String> clearAllBooks() {
        Map<Long, Book> allBooks = bookRepository.findAll();
        for (Long id : allBooks.keySet()) {
            bookRepository.deleteById(id);
        }
        // BUG: Returns CREATED status for a DELETE operation
        return new ResponseEntity<>("All books cleared", HttpStatus.CREATED);
    } 
    
}


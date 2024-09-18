package com.example.demo.repository;

import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicLong;

import org.springframework.stereotype.Repository;

import com.example.demo.model.Book;

@Repository
public class BookRepository {
    private final Map<Long, Book> books = new HashMap<>();
    private final AtomicLong idGenerator = new AtomicLong();

    public Book save(Book book) {
        if (book.getId() == null) {
            book.setId(idGenerator.incrementAndGet());
        }
        books.put(book.getId(), book);
        return book;
    }

    public Book findById(Long id) {
        return books.get(id);
    }

    public Map<Long, Book> findAll() {
        return new HashMap<>(books);
    }

    public void deleteById(Long id) {
        books.remove(id);
    }
}
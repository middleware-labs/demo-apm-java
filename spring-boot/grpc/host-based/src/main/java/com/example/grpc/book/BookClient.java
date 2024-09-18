package com.example.grpc.book;

import java.util.concurrent.TimeUnit;

import io.grpc.ManagedChannel;
import io.grpc.ManagedChannelBuilder;

public class BookClient {
    private final BookServiceGrpc.BookServiceBlockingStub blockingStub;

    public BookClient(ManagedChannel channel) {
        blockingStub = BookServiceGrpc.newBlockingStub(channel);
    }

    public void createBook(String title, String author, String isbn) {
        Book request = Book.newBuilder().setTitle(title).setAuthor(author).setIsbn(isbn).build();
        Book response = blockingStub.createBook(request);
        System.out.println("Created book with ID: " + response.getId());
    }

    public void getBook(long id) {
        BookId request = BookId.newBuilder().setId(id).build();
        try {
            Book book = blockingStub.getBook(request);
            System.out.println("Book found: " + book);
        } catch (Exception e) {
            System.out.println("Book not found");
        }
    }

    public void listBooks() {
        Empty request = Empty.getDefaultInstance();
        BookList response = blockingStub.listBooks(request);
        System.out.println("Books:");
        for (Book book : response.getBooksList()) {
            System.out.println(book);
        }
    }

    public void updateBook(long id, String title, String author, String isbn) {
        Book request = Book.newBuilder().setId(id).setTitle(title).setAuthor(author).setIsbn(isbn).build();
        try {
            Book response = blockingStub.updateBook(request);
            System.out.println("Updated book: " + response);
        } catch (Exception e) {
            System.out.println("Book not found");
        }
    }

    public void deleteBook(long id) {
        BookId request = BookId.newBuilder().setId(id).build();
        try {
            blockingStub.deleteBook(request);
            System.out.println("Book deleted");
        } catch (Exception e) {
            System.out.println("Book not found");
        }
    }

    public static void main(String[] args) throws Exception {
        String target = "localhost:50051";
        ManagedChannel channel = ManagedChannelBuilder.forTarget(target)
                .usePlaintext()
                .build();
        try {
            BookClient client = new BookClient(channel);

            // Create books
            client.createBook("The Great Gatsby", "F. Scott Fitzgerald", "9780743273565");
            client.createBook("To Kill a Mockingbird", "Harper Lee", "9780446310789");

            // List books
            client.listBooks();

            // Get a book
            client.getBook(1);

            // Update a book
            client.updateBook(1, "The Great Gatsby", "F. Scott Fitzgerald", "1234567890");

            // Delete a book
            // client.deleteBook(2);

            // List books again
            client.listBooks();

        } finally {
            channel.shutdownNow().awaitTermination(5, TimeUnit.SECONDS);
        }
    }
}
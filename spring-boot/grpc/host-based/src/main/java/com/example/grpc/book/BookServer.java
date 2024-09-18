package com.example.grpc.book;

import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

import io.grpc.Server;
import io.grpc.ServerBuilder;
import io.grpc.stub.StreamObserver;

public class BookServer {
    private final int port;
    private final Server server;
    private final Map<Long, Book> books = new ConcurrentHashMap<>();
    private final AtomicLong idGenerator = new AtomicLong();

    public BookServer(int port) {
        this.port = port;
        this.server = ServerBuilder.forPort(port)
                .addService(new BookServiceImpl())
                .build();
    }

    public void start() throws IOException {
        server.start();
        System.out.println("Server started, listening on " + port);
        Runtime.getRuntime().addShutdownHook(new Thread() {
            @Override
            public void run() {
                System.err.println("Shutting down gRPC server");
                BookServer.this.stop();
                System.err.println("Server shut down");
            }
        });
    }

    public void stop() {
        if (server != null) {
            server.shutdown();
        }
    }

    private class BookServiceImpl extends BookServiceGrpc.BookServiceImplBase {
        @Override
        public void createBook(Book request, StreamObserver<Book> responseObserver) {
            long id = idGenerator.incrementAndGet();
            Book book = request.toBuilder().setId(id).build();
            books.put(id, book);
            responseObserver.onNext(book);
            responseObserver.onCompleted();
        }

        @Override
        public void getBook(BookId request, StreamObserver<Book> responseObserver) {
            Book book = books.get(request.getId());
            if (book != null) {
                responseObserver.onNext(book);
            } else {
                responseObserver.onError(new RuntimeException("Book not found"));
            }
            responseObserver.onCompleted();
        }

        @Override
        public void listBooks(Empty request, StreamObserver<BookList> responseObserver) {
            BookList.Builder listBuilder = BookList.newBuilder();
            listBuilder.addAllBooks(books.values());
            responseObserver.onNext(listBuilder.build());
            responseObserver.onCompleted();
        }

        @Override
        public void updateBook(Book request, StreamObserver<Book> responseObserver) {
            if (books.containsKey(request.getId())) {
                books.put(request.getId(), request);
                responseObserver.onNext(request);
            } else {
                responseObserver.onError(new RuntimeException("Book not found"));
            }
            responseObserver.onCompleted();
        }

        @Override
        public void deleteBook(BookId request, StreamObserver<Empty> responseObserver) {
            if (books.remove(request.getId()) != null) {
                responseObserver.onNext(Empty.getDefaultInstance());
            } else {
                responseObserver.onError(new RuntimeException("Book not found"));
            }
            responseObserver.onCompleted();
        }
    }

    public static void main(String[] args) throws IOException, InterruptedException {
        BookServer server = new BookServer(50051);
        server.start();
        server.server.awaitTermination();
    }
}
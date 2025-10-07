class Book {
  final int bookId;
  final String title;
  final String author;
  final String? category;
  final String? description;
  final int totalCopies;
  final int availableCopies;
  final String? coverImage;

  Book({
    required this.bookId,
    required this.title,
    required this.author,
    this.category,
    this.description,
    required this.totalCopies,
    required this.availableCopies,
    this.coverImage,
  });

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      bookId: int.parse(map['book_id'].toString()),
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      category: map['category'],
      description: map['description'],
      totalCopies: int.parse(map['total_copies'].toString()),
      availableCopies: int.parse(map['available_copies'].toString()),
      coverImage: map['cover_image'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'book_id': bookId,
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'total_copies': totalCopies,
      'available_copies': availableCopies,
      'cover_image': coverImage,
    };
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'total_copies': totalCopies,
      'available_copies': availableCopies,
      'cover_image': coverImage,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'book_id': bookId,
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'total_copies': totalCopies,
      'available_copies': availableCopies,
      'cover_image': coverImage,
    };
  }

  bool get isAvailable => availableCopies > 0;
  
  String get availabilityStatus => 
      availableCopies > 0 ? 'Available' : 'Unavailable';
}

class BookResponse {
  final String message;
  final List<Book> books;

  BookResponse({
    required this.message,
    required this.books,
  });

  factory BookResponse.fromMap(Map<String, dynamic> map) {
    List<dynamic> booksList = map['books'] ?? [];
    return BookResponse(
      message: map['message'] ?? '',
      books: booksList.map((book) => Book.fromMap(book)).toList(),
    );
  }
}

class SingleBookResponse {
  final String message;
  final Book book;

  SingleBookResponse({
    required this.message,
    required this.book,
  });

  factory SingleBookResponse.fromMap(Map<String, dynamic> map) {
    return SingleBookResponse(
      message: map['message'] ?? '',
      book: Book.fromMap(map['book'] ?? {}),
    );
  }
}

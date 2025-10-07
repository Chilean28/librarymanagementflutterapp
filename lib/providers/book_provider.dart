import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/articleservice.dart' as bookService;

class BookProvider extends ChangeNotifier {
  List<Book> _books = [];
  List<Book> _filteredBooks = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = '';

  List<Book> get books => _filteredBooks.isNotEmpty ? _filteredBooks : _books;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Load all books
  Future<void> loadBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await bookService.getBooks();
      _books = response.books;
      _applyFilters();
    } catch (e) {
      print('Error loading books: $e');
      _books = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Search books
  Future<void> searchBooks(String query) async {
    _searchQuery = query;
    _isLoading = true;
    notifyListeners();

    try {
      if (query.isEmpty) {
        await loadBooks();
      } else {
        final response = await bookService.searchBooks(query);
        _books = response.books;
        _applyFilters();
      }
    } catch (e) {
      print('Error searching books: $e');
      _books = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Filter books by category
  Future<void> filterByCategory(String category) async {
    _selectedCategory = category;
    _isLoading = true;
    notifyListeners();

    try {
      if (category.isEmpty) {
        await loadBooks();
      } else {
        final response = await bookService.getBooksByCategory(category);
        _books = response.books;
        _applyFilters();
      }
    } catch (e) {
      print('Error filtering books: $e');
      _books = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Get book by ID
  Future<Book?> getBookById(int bookId) async {
    try {
      final response = await bookService.getBookById(bookId);
      return response.book;
    } catch (e) {
      print('Error getting book: $e');
      return null;
    }
  }

  // Create new book
  Future<bool> createBook(Book book) async {
    _isLoading = true;
    notifyListeners();

    try {
      await bookService.createBook(book);
      await loadBooks(); // Refresh the list
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Update book
  Future<bool> updateBook(Book book) async {
    _isLoading = true;
    notifyListeners();

    try {
      await bookService.updateBook(book);
      await loadBooks(); // Refresh the list
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Delete book
  Future<bool> deleteBook(int bookId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await bookService.deleteBook(bookId);
      await loadBooks(); // Refresh the list
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Get available categories
  List<String> getCategories() {
    final categories = _books.map((book) => book.category).where((category) => category != null).cast<String>().toSet().toList();
    categories.sort();
    return categories;
  }

  // Get available books (with copies > 0)
  List<Book> getAvailableBooks() {
    return _books.where((book) => book.availableCopies > 0).toList();
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = '';
    _filteredBooks = [];
    notifyListeners();
  }

  // Apply current filters
  void _applyFilters() {
    _filteredBooks = _books.where((book) {
      bool matchesSearch = _searchQuery.isEmpty || 
          book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.author.toLowerCase().contains(_searchQuery.toLowerCase());
      
      bool matchesCategory = _selectedCategory.isEmpty || 
          book.category == _selectedCategory;
      
      return matchesSearch && matchesCategory;
    }).toList();
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/borrow.dart';

class BorrowService {
  static const String baseUrl = "http://172.21.3.99/api4flutter";

  // Borrow a book
  static Future<BorrowResponse> borrowBook({
    required int userId,
    required int bookId,
    int daysToReturn = 14,
  }) async {
    final url = Uri.parse("$baseUrl/borrows/borrow.php");
    
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'user_id': userId,
          'book_id': bookId,
          'days_to_return': daysToReturn,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Borrow response status: ${response.statusCode}');
      print('Borrow response body: ${response.body}');

      if (response.statusCode == 201) {
        if (response.body.isEmpty) {
          throw Exception('Server returned empty response. Please check if the backend server is properly configured.');
        }
        
        try {
          final data = json.decode(response.body);
          print('Parsed borrow data: $data');
          return BorrowResponse.fromMap(data);
        } catch (e) {
          print('JSON parsing error: $e');
          print('Response body: ${response.body}');
          throw Exception('Failed to parse server response: ${e.toString()}');
        }
      } else if (response.statusCode == 400) {
        // Handle business logic errors (like "already borrowed")
        if (response.body.isEmpty) {
          throw Exception('Bad request: No response from server.');
        }
        
        try {
          final errorData = json.decode(response.body);
          throw Exception(errorData['message'] ?? 'Bad request: ${response.body}');
        } catch (e) {
          throw Exception('Bad request: ${response.body}');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Borrow endpoint not found. Please check if the backend API is properly set up.');
      } else {
        if (response.body.isEmpty) {
          throw Exception('Server error (${response.statusCode}): No response from server.');
        }
        
        try {
          final errorData = json.decode(response.body);
          throw Exception(errorData['message'] ?? 'Failed to borrow book with status ${response.statusCode}');
        } catch (e) {
          throw Exception('Server error (${response.statusCode}): ${response.body}');
        }
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Connection timeout. Please check if the server is running at $baseUrl');
      } else if (e.toString().contains('SocketException')) {
        throw Exception('Cannot connect to server. Please check your network connection and server status.');
      } else {
        rethrow;
      }
    }
  }

  // Return a book
  static Future<ReturnResponse> returnBook(int borrowId) async {
    print('ReturnService: Returning book with ID: $borrowId');
    
    if (borrowId <= 0) {
      throw Exception('Invalid borrow ID: $borrowId');
    }
    
    final url = Uri.parse("$baseUrl/borrows/return.php");
    
    try {
      print('Sending return request to: $url');
      print('Request body: ${json.encode({'borrow_id': borrowId})}');
      
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'borrow_id': borrowId,
        }),
      ).timeout(const Duration(seconds: 10));
      
      print('Request completed successfully');

      print('Return response status: ${response.statusCode}');
      print('Return response body: ${response.body}');
      print('Response body is empty: ${response.body.isEmpty}');
      print('Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          throw Exception('Server returned empty response. Please check if the backend server is properly configured.');
        }
        
        try {
          print('Attempting to parse JSON...');
          final data = json.decode(response.body);
          print('JSON parsing successful');
          print('Parsed return data: $data');
          print('Data type: ${data.runtimeType}');
          print('Data keys: ${data.keys.toList()}');
          if (data['return'] != null) {
            print('Return data: ${data['return']}');
            print('Return data type: ${data['return'].runtimeType}');
          }
          print('Creating ReturnResponse...');
          final result = ReturnResponse.fromMap(data);
          print('ReturnResponse created successfully');
          return result;
        } catch (e) {
          print('JSON parsing error: $e');
          print('Error type: ${e.runtimeType}');
          print('Response body: ${response.body}');
          print('Response body length: ${response.body.length}');
          print('Response body is empty: ${response.body.isEmpty}');
          print('Response body starts with: ${response.body.substring(0, response.body.length > 50 ? 50 : response.body.length)}');
          throw Exception('Failed to parse server response: ${e.toString()}');
        }
      } else if (response.statusCode == 400) {
        // Handle business logic errors (like "already returned")
        if (response.body.isEmpty) {
          throw Exception('Bad request: No response from server.');
        }
        
        try {
          final errorData = json.decode(response.body);
          final message = errorData['message'] ?? 'Bad request: ${response.body}';
          if (message.contains('already returned') || message.contains('not found')) {
            throw Exception('This book has already been returned or the borrow record was not found.');
          }
          throw Exception(message);
        } catch (e) {
          throw Exception('Bad request: ${response.body}');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Return endpoint not found. Please check if the backend API is properly set up.');
      } else {
        if (response.body.isEmpty) {
          throw Exception('Server error (${response.statusCode}): No response from server.');
        }
        
        try {
          final errorData = json.decode(response.body);
          throw Exception(errorData['message'] ?? 'Failed to return book with status ${response.statusCode}');
        } catch (e) {
          throw Exception('Server error (${response.statusCode}): ${response.body}');
        }
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Connection timeout. Please check if the server is running at $baseUrl');
      } else if (e.toString().contains('SocketException')) {
        throw Exception('Cannot connect to server. Please check your network connection and server status.');
      } else {
        rethrow;
      }
    }
  }

  // Get user's borrow history
  static Future<BorrowHistoryResponse> getBorrowHistory({
    required int userId,
    String status = 'all', // all, borrowed, returned, overdue
  }) async {
    final url = Uri.parse("$baseUrl/borrows/history.php?user_id=$userId&status=$status");
    
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return BorrowHistoryResponse.fromMap(data);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to get borrow history');
    }
  }

  // Get current borrowed books
  static Future<BorrowHistoryResponse> getCurrentBorrows(int userId) async {
    return getBorrowHistory(userId: userId, status: 'borrowed');
  }

  // Get returned books
  static Future<BorrowHistoryResponse> getReturnedBooks(int userId) async {
    return getBorrowHistory(userId: userId, status: 'returned');
  }

  // Get overdue books for a user
  static Future<OverdueResponse> getOverdueBooks(int userId) async {
    final url = Uri.parse("$baseUrl/borrows/overdue.php?user_id=$userId");
    
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return OverdueResponse.fromMap(data);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to get overdue books');
    }
  }

  // Get all overdue books (admin function)
  static Future<OverdueResponse> getAllOverdueBooks() async {
    final url = Uri.parse("$baseUrl/borrows/overdue.php");
    
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return OverdueResponse.fromMap(data);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to get overdue books');
    }
  }

  // Check if user has overdue books
  static Future<bool> hasOverdueBooks(int userId) async {
    try {
      final overdueResponse = await getOverdueBooks(userId);
      return overdueResponse.overdueBooks.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Get borrow statistics for user
  static Future<BorrowStatistics> getBorrowStatistics(int userId) async {
    try {
      final historyResponse = await getBorrowHistory(userId: userId);
      return historyResponse.statistics;
    } catch (e) {
      throw Exception('Failed to get borrow statistics');
    }
  }

  // Check if user can borrow more books (optional limit)
  static Future<bool> canBorrowBook(int userId) async {
    try {
      final stats = await getBorrowStatistics(userId);
      // You can set a limit here, e.g., max 5 books at a time
      const maxBorrows = 5;
      return stats.currentBorrows < maxBorrows;
    } catch (e) {
      return false;
    }
  }

  // Get books borrowed by user with details
  static Future<List<Borrow>> getUserBorrowedBooks(int userId) async {
    try {
      final historyResponse = await getCurrentBorrows(userId);
      return historyResponse.borrows;
    } catch (e) {
      return [];
    }
  }

  // Get all borrows (admin function)
  static Future<List<Borrow>> getAllBorrows({String status = 'all'}) async {
    final url = Uri.parse("$baseUrl/borrows/borrow.php?status=$status");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> borrowsList = data['borrows'] ?? [];
        return borrowsList.map((borrow) => Borrow.fromMap(borrow)).toList();
      } else {
        print('Admin borrows endpoint returned status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching admin borrows: $e');
      return [];
    }
  }

  // Extend borrow period
  static Future<Borrow> extendBorrow(int borrowId) async {
    final url = Uri.parse("$baseUrl/borrows/extend.php");

    final response = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        'borrow_id': borrowId,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Borrow.fromMap(data['borrow']);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to extend borrow');
    }
  }
}

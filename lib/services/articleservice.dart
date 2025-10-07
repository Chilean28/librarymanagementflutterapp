import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/book.dart';

BookResponse bookDataFromMap(String str) =>
    BookResponse.fromMap(json.decode(str));

Future<BookResponse> getBooks() async {
  const String url = "http://172.21.3.99/api4flutter/read.php";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    return compute(bookDataFromMap, response.body);
  } else {
    throw Exception("Error while reading books: ${response.statusCode}");
  }
}

Future<BookResponse> searchBooks(String query) async {
  final String url = "http://172.21.3.99/api4flutter/read.php?search=$query";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    return compute(bookDataFromMap, response.body);
  } else {
    throw Exception("Error while searching books: ${response.statusCode}");
  }
}

Future<BookResponse> getBooksByCategory(String category) async {
  final String url = "http://172.21.3.99/api4flutter/read.php?category=$category";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    return compute(bookDataFromMap, response.body);
  } else {
    throw Exception("Error while fetching books by category: ${response.statusCode}");
  }
}

Future<SingleBookResponse> getBookById(int bookId) async {
  final String url = "http://172.21.3.99/api4flutter/read.php?book_id=$bookId";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    return SingleBookResponse.fromMap(data);
  } else {
    throw Exception("Error while fetching book: ${response.statusCode}");
  }
}

Future<String> createBook(Book book) async {
  String url = "http://172.21.3.99/api4flutter/write.php";

  http.Response response = await http.post(
    Uri.parse(url),
    headers: {"Content-Type": "application/json"},
    body: json.encode(book.toCreateMap()),
  );

  if (response.statusCode == 201) {
    return response.body;
  } else {
    throw Exception(
      "Error while creating book: ${response.statusCode}, Body: ${response.body}",
    );
  }
}

Future<String> updateBook(Book book) async {
  String url = "http://172.21.3.99/api4flutter/update.php";
  final body = json.encode(book.toUpdateMap());

  print("Sending to $url -> $body");

  http.Response response = await http.put(
    Uri.parse(url),
    headers: {"Content-Type": "application/json"},
    body: body,
  );

  print("Response [${response.statusCode}] -> ${response.body}");

  if (response.statusCode == 200) {
    return response.body;
  } else {
    throw Exception(
        "Error while updating book: ${response.statusCode}, Body: ${response.body}");
  }
}

Future<String> deleteBook(int bookId) async {
  String url = "http://172.21.3.99/api4flutter/delete.php";
  final body = json.encode({"book_id": bookId});

  print("Sending DELETE to $url -> $body");

  final request = http.Request("DELETE", Uri.parse(url))
    ..headers["Content-Type"] = "application/json"
    ..body = body;

  final response = await request.send();
  final responseBody = await response.stream.bytesToString();

  print("Response [${response.statusCode}] -> $responseBody");

  if (response.statusCode == 200) {
    return responseBody;
  } else {
    throw Exception(
        "Error while deleting book: ${response.statusCode}, Body: $responseBody");
  }
}
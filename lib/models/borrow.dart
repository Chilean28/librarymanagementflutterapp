class Borrow {
  final int borrowId;
  final int userId;
  final int bookId;
  final String borrowDate;
  final String dueDate;
  final String? returnDate;
  final String status;
  final String? userName;
  final String? bookTitle;
  final String? bookAuthor;
  final String? currentStatus;
  final int daysOverdue;

  Borrow({
    required this.borrowId,
    required this.userId,
    required this.bookId,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    this.userName,
    this.bookTitle,
    this.bookAuthor,
    this.currentStatus,
    required this.daysOverdue,
  });

  factory Borrow.fromMap(Map<String, dynamic> map) {
    return Borrow(
      borrowId: int.parse(map['borrow_id'].toString()),
      userId: int.parse(map['user_id'].toString()),
      bookId: int.parse(map['book_id'].toString()),
      borrowDate: map['borrow_date'] ?? '',
      dueDate: map['due_date'] ?? '',
      returnDate: map['return_date'],
      status: map['status'] ?? '',
      userName: map['user_name'] ?? map['full_name'],
      bookTitle: map['book_title'] ?? map['title'],
      bookAuthor: map['book_author'] ?? map['author'],
      currentStatus: map['current_status'],
      daysOverdue: int.parse((map['days_overdue'] ?? 0).toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'borrow_id': borrowId,
      'user_id': userId,
      'book_id': bookId,
      'borrow_date': borrowDate,
      'due_date': dueDate,
      'return_date': returnDate,
      'status': status,
      'user_name': userName,
      'title': bookTitle,
      'author': bookAuthor,
      'current_status': currentStatus,
      'days_overdue': daysOverdue,
    };
  }

  bool get isOverdue => daysOverdue > 0;
  bool get isReturned => status == 'returned';
  bool get isBorrowed => status == 'borrowed';
}

class BorrowRequest {
  final int userId;
  final int bookId;
  final int daysToReturn;

  BorrowRequest({
    required this.userId,
    required this.bookId,
    this.daysToReturn = 14,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'book_id': bookId,
      'days_to_return': daysToReturn,
    };
  }
}

class BorrowResponse {
  final String message;
  final int? borrowId;
  final String? borrowDate;
  final String? dueDate;
  final String? bookTitle;
  final String? bookAuthor;
  final String? userName;
  final String? status;

  BorrowResponse({
    required this.message,
    this.borrowId,
    this.borrowDate,
    this.dueDate,
    this.bookTitle,
    this.bookAuthor,
    this.userName,
    this.status,
  });

  factory BorrowResponse.fromMap(Map<String, dynamic> map) {
    // Handle nested borrow object
    final borrowData = map['borrow'] ?? {};
    
    return BorrowResponse(
      message: map['message'] ?? '',
      borrowId: borrowData['borrow_id'] != null ? int.parse(borrowData['borrow_id'].toString()) : null,
      borrowDate: borrowData['borrow_date'],
      dueDate: borrowData['due_date'],
      bookTitle: borrowData['title'] ?? borrowData['book_title'],
      bookAuthor: borrowData['author'] ?? borrowData['book_author'],
      userName: borrowData['full_name'] ?? borrowData['user_name'],
      status: borrowData['status'] ?? 'borrowed',
    );
  }
}

class ReturnRequest {
  final int borrowId;

  ReturnRequest({
    required this.borrowId,
  });

  Map<String, dynamic> toMap() {
    return {
      'borrow_id': borrowId,
    };
  }
}

class ReturnResponse {
  final String message;
  final int? borrowId;
  final String? borrowDate;
  final String? dueDate;
  final String? returnDate;
  final String? bookTitle;
  final String? bookAuthor;
  final String? userName;
  final String? returnStatus;

  ReturnResponse({
    required this.message,
    this.borrowId,
    this.borrowDate,
    this.dueDate,
    this.returnDate,
    this.bookTitle,
    this.bookAuthor,
    this.userName,
    this.returnStatus,
  });

  factory ReturnResponse.fromMap(Map<String, dynamic> map) {
    print('ReturnResponse.fromMap called with: $map');
    
    // Handle nested return object
    final returnData = map['return'] ?? {};
    print('Return data: $returnData');
    
    try {
      return ReturnResponse(
        message: map['message'] ?? '',
        borrowId: returnData['borrow_id'] != null ? int.parse(returnData['borrow_id'].toString()) : null,
        borrowDate: returnData['borrow_date'],
        dueDate: returnData['due_date'],
        returnDate: returnData['return_date'],
        bookTitle: returnData['title'] ?? returnData['book_title'],
        bookAuthor: returnData['author'] ?? returnData['book_author'],
        userName: returnData['full_name'] ?? returnData['user_name'],
        returnStatus: returnData['return_status'],
      );
    } catch (e) {
      print('Error in ReturnResponse.fromMap: $e');
      print('Map keys: ${map.keys.toList()}');
      print('Return data keys: ${returnData.keys.toList()}');
      rethrow;
    }
  }
}

class BorrowHistoryResponse {
  final List<Borrow> borrows;
  final BorrowStatistics statistics;
  final String filter;

  BorrowHistoryResponse({
    required this.borrows,
    required this.statistics,
    required this.filter,
  });

  factory BorrowHistoryResponse.fromMap(Map<String, dynamic> map) {
    List<dynamic> borrowsList = map['borrows'] ?? [];
    return BorrowHistoryResponse(
      borrows: borrowsList.map((borrow) => Borrow.fromMap(borrow)).toList(),
      statistics: BorrowStatistics.fromMap(map['statistics'] ?? {}),
      filter: map['filter'] ?? 'all',
    );
  }
}

class BorrowStatistics {
  final int totalBorrows;
  final int currentBorrows;
  final int completedBorrows;
  final int overdueBorrows;

  BorrowStatistics({
    required this.totalBorrows,
    required this.currentBorrows,
    required this.completedBorrows,
    required this.overdueBorrows,
  });

  factory BorrowStatistics.fromMap(Map<String, dynamic> map) {
    return BorrowStatistics(
      totalBorrows: int.parse((map['total_borrows'] ?? 0).toString()),
      currentBorrows: int.parse((map['current_borrows'] ?? 0).toString()),
      completedBorrows: int.parse((map['completed_borrows'] ?? 0).toString()),
      overdueBorrows: int.parse((map['overdue_borrows'] ?? 0).toString()),
    );
  }
}

class OverdueResponse {
  final List<Borrow> overdueBooks;
  final OverdueStatistics statistics;
  final int? userId;

  OverdueResponse({
    required this.overdueBooks,
    required this.statistics,
    this.userId,
  });

  factory OverdueResponse.fromMap(Map<String, dynamic> map) {
    List<dynamic> overdueList = map['overdue_books'] ?? [];
    return OverdueResponse(
      overdueBooks: overdueList.map((book) => Borrow.fromMap(book)).toList(),
      statistics: OverdueStatistics.fromMap(map['statistics'] ?? {}),
      userId: map['user_id'],
    );
  }
}

class OverdueStatistics {
  final int overdueCount;
  final int totalOverdueDays;

  OverdueStatistics({
    required this.overdueCount,
    required this.totalOverdueDays,
  });

  factory OverdueStatistics.fromMap(Map<String, dynamic> map) {
    return OverdueStatistics(
      overdueCount: int.parse((map['overdue_count'] ?? 0).toString()),
      totalOverdueDays: int.parse((map['total_overdue_days'] ?? 0).toString()),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../services/borrow_service.dart';
import '../models/borrow.dart';
import '../models/user.dart';
import 'book_detail_page.dart';

class UserBorrowsPage extends StatefulWidget {
  const UserBorrowsPage({super.key});

  @override
  State<UserBorrowsPage> createState() => _UserBorrowsPageState();
}

class _UserBorrowsPageState extends State<UserBorrowsPage> {
  List<Borrow> _currentBorrows = [];
  List<Borrow> _overdueBooks = [];
  List<Borrow> _returnedBooks = [];
  bool _isLoading = false;
  String _selectedTab = 'current';

  @override
  void initState() {
    super.initState();
    _loadBorrows();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when page becomes visible (with a small delay to ensure context is ready)
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _loadBorrows();
      }
    });
  }

  Future<void> _loadBorrows() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user != null) {
        // Load current borrows
        final currentResponse = await BorrowService.getCurrentBorrows(authProvider.user!.userId);
        setState(() {
          _currentBorrows = currentResponse.borrows;
        });

        // Load overdue books
        final overdueResponse = await BorrowService.getOverdueBooks(authProvider.user!.userId);
        setState(() {
          _overdueBooks = overdueResponse.overdueBooks;
        });

        // Load returned books
        final returnedResponse = await BorrowService.getReturnedBooks(authProvider.user!.userId);
        setState(() {
          _returnedBooks = returnedResponse.borrows;
        });
      }
    } catch (e) {
      print('Error loading borrows: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load borrows: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _returnBook(int borrowId) async {
    print('Attempting to return book with ID: $borrowId');
    
    // Check if the borrow is actually current (not already returned)
    final currentBorrow = _currentBorrows.firstWhere(
      (borrow) => borrow.borrowId == borrowId,
      orElse: () => throw Exception('Borrow not found in current borrows'),
    );
    
    if (currentBorrow.status != 'borrowed') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('This book has already been returned'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    try {
      await BorrowService.returnBook(borrowId);
      await _loadBorrows();
      
      // Refresh home page data (books availability)
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      await bookProvider.loadBooks();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Book returned successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to return book: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _extendDueDate(int borrowId) async {
    try {
      await BorrowService.extendBorrow(borrowId);
      await _loadBorrows();
      
      // Refresh home page data (books availability)
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      await bookProvider.loadBooks();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Due date extended successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to extend due date: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'borrowed':
        return Colors.blue;
      case 'returned':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'borrowed':
        return Icons.bookmark;
      case 'returned':
        return Icons.check_circle;
      case 'overdue':
        return Icons.warning;
      default:
        return Icons.help;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Borrows'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Tab selector
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 'current'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTab == 'current' ? Theme.of(context).primaryColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        'Current (${_currentBorrows.length})',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedTab == 'current' ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 'overdue'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTab == 'overdue' ? Colors.red : Colors.transparent,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        'Overdue (${_overdueBooks.length})',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedTab == 'overdue' ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 'history'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTab == 'history' ? Colors.green : Colors.transparent,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        'History (${_returnedBooks.length})',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedTab == 'history' ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadBorrows,
                    child: _buildBorrowsList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBorrowsList() {
    final borrows = _selectedTab == 'current'
        ? _currentBorrows
        : _selectedTab == 'overdue'
            ? _overdueBooks
            : _returnedBooks;

    if (borrows.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _selectedTab == 'current'
                  ? Icons.bookmark_border
                  : _selectedTab == 'overdue'
                      ? Icons.warning_amber
                      : Icons.history,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _selectedTab == 'current'
                  ? 'No books currently borrowed'
                  : _selectedTab == 'overdue'
                      ? 'No overdue books'
                      : 'No borrow history',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedTab == 'current'
                  ? 'Browse books to start borrowing!'
                  : _selectedTab == 'overdue'
                      ? 'Return your overdue books to avoid fines.'
                      : 'Your returned books will appear here.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: borrows.length,
      itemBuilder: (context, index) {
        final borrow = borrows[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(borrow.status).withOpacity(0.1),
              child: Icon(
                _getStatusIcon(borrow.status),
                color: _getStatusColor(borrow.status),
              ),
            ),
            title: Text(
              borrow.bookTitle ?? 'Unknown Book',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${borrow.bookAuthor ?? 'Unknown Author'}'),
                Text('Borrowed: ${_formatDate(borrow.borrowDate)}'),
                Text('Due: ${_formatDate(borrow.dueDate)}'),
                if (borrow.daysOverdue > 0)
                  Text(
                    '${borrow.daysOverdue} days overdue',
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            trailing: _selectedTab == 'current' && borrow.status == 'borrowed'
                ? PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'return') {
                        _returnBook(borrow.borrowId);
                      } else if (value == 'extend') {
                        _extendDueDate(borrow.borrowId);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'return',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle),
                            SizedBox(width: 8),
                            Text('Return Book'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'extend',
                        child: Row(
                          children: [
                            Icon(Icons.schedule),
                            SizedBox(width: 8),
                            Text('Extend Due Date'),
                          ],
                        ),
                      ),
                    ],
                  )
                : null,
            onTap: () {
              // Navigate to book details if we have book ID
              if (borrow.bookId > 0) {
                // TODO: Navigate to book detail page
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Book details for: ${borrow.bookTitle ?? 'Unknown Book'}')),
                );
              }
            },
          ),
        );
      },
    );
  }
}

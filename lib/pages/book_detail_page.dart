import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/book_provider.dart';
import '../providers/auth_provider.dart';
import '../services/borrow_service.dart';

class BookDetailPage extends StatefulWidget {
  final Book book;

  const BookDetailPage({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBookDetails();
  }

  Future<void> _loadBookDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Refresh book details in case they've been updated
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      await bookProvider.loadBooks();
    } catch (e) {
      print('Error loading book details: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _borrowBook() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (!authProvider.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to borrow books'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!widget.book.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This book is not available for borrowing'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show borrow duration selection dialog
    final borrowDetails = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _BorrowDurationDialog(bookTitle: widget.book.title),
    );

    if (borrowDetails != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final bookProvider = Provider.of<BookProvider>(context, listen: false);

        // Actually borrow the book with selected duration
        await BorrowService.borrowBook(
          userId: authProvider.user!.userId,
          bookId: widget.book.bookId,
          daysToReturn: borrowDetails['days'] as int,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully borrowed "${widget.book.title}" for ${borrowDetails['days']} days'),
              backgroundColor: Colors.green,
            ),
          );

          // Update local book state to reflect new availability
          setState(() {
            // The book is now borrowed, so it's no longer available
            // Note: This is a simplified update. In a real app, you'd want to refresh from the provider
          });

          // Refresh books list to update availability for other users
          await bookProvider.loadBooks();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to borrow book: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar with book cover
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).primaryColor.withOpacity(0.8),
                      Theme.of(context).primaryColor.withOpacity(0.6),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      widget.book.coverImage != null && widget.book.coverImage!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                widget.book.coverImage!,
                                width: 120,
                                height: 160,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.book,
                                    size: 80,
                                    color: Colors.white,
                                  );
                                },
                              ),
                            )
                          : Icon(
                              Icons.book,
                              size: 80,
                              color: Colors.white,
                            ),
                      const SizedBox(height: 16),
                      Text(
                        widget.book.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'by ${widget.book.author}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: _loadBookDetails,
              ),
            ],
          ),

          // Book details content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Availability status
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.book.isAvailable 
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.book.isAvailable 
                            ? Colors.green 
                            : Colors.red,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.book.isAvailable 
                              ? Icons.check_circle 
                              : Icons.cancel,
                          color: widget.book.isAvailable 
                              ? Colors.green 
                              : Colors.red,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.book.isAvailable 
                                    ? 'Available for Borrowing' 
                                    : 'Currently Unavailable',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: widget.book.isAvailable 
                                      ? Colors.green 
                                      : Colors.red,
                                ),
                              ),
                              Text(
                                '${widget.book.availableCopies} of ${widget.book.totalCopies} copies available',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Book information
                  _buildInfoSection('Book Information', [
                    _buildInfoRow('Title', widget.book.title),
                    _buildInfoRow('Author', widget.book.author),
                    if (widget.book.category != null)
                      _buildInfoRow('Category', widget.book.category!),
                  ]),

                  const SizedBox(height: 24),

                  // Description
                  if (widget.book.description != null && widget.book.description!.isNotEmpty) ...[
                    _buildInfoSection('Description', [
                      Text(
                        widget.book.description!,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 24),
                  ],

                  // Copy information
                  _buildInfoSection('Copy Information', [
                    _buildInfoRow('Total Copies', widget.book.totalCopies.toString()),
                    _buildInfoRow('Available Copies', widget.book.availableCopies.toString()),
                    _buildInfoRow('Borrowed Copies', (widget.book.totalCopies - widget.book.availableCopies).toString()),
                  ]),

                  const SizedBox(height: 32),

                  // Action buttons
                  if (widget.book.isAvailable) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _borrowBook,
                        icon: _isLoading 
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.bookmark_add),
                        label: Text(_isLoading ? 'Processing...' : 'Borrow This Book'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Additional actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Share functionality coming soon!')),
                            );
                          },
                          icon: const Icon(Icons.share),
                          label: const Text('Share'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Add to favorites functionality coming soon!')),
                            );
                          },
                          icon: const Icon(Icons.favorite_border),
                          label: const Text('Favorite'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

}

class _BorrowDurationDialog extends StatefulWidget {
  final String bookTitle;

  const _BorrowDurationDialog({required this.bookTitle});

  @override
  State<_BorrowDurationDialog> createState() => _BorrowDurationDialogState();
}

class _BorrowDurationDialogState extends State<_BorrowDurationDialog> {
  int _selectedDays = 14;
  final List<int> _durationOptions = [7, 14, 21, 30];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Borrow Duration'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How long would you like to borrow "${widget.bookTitle}"?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          
          // Duration options
          ..._durationOptions.map((days) => RadioListTile<int>(
            title: Text(_getDurationLabel(days)),
            subtitle: Text(_getDueDate(days)),
            value: days,
            groupValue: _selectedDays,
            onChanged: (value) {
              setState(() {
                _selectedDays = value!;
              });
            },
          )),
          
          const SizedBox(height: 16),
          
          // Custom duration option
          const Divider(),
          const Text(
            'Or enter custom duration:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Days',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onChanged: (value) {
                    final days = int.tryParse(value);
                    if (days != null && days > 0 && days <= 365) {
                      setState(() {
                        _selectedDays = days;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'days',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop({
            'days': _selectedDays,
            'dueDate': _getDueDate(_selectedDays),
          }),
          child: const Text('Borrow'),
        ),
      ],
    );
  }

  String _getDurationLabel(int days) {
    if (days == 7) return '1 Week';
    if (days == 14) return '2 Weeks (Standard)';
    if (days == 21) return '3 Weeks';
    if (days == 30) return '1 Month';
    return '$days Days';
  }

  String _getDueDate(int days) {
    final dueDate = DateTime.now().add(Duration(days: days));
    return 'Due: ${dueDate.day}/${dueDate.month}/${dueDate.year}';
  }
}


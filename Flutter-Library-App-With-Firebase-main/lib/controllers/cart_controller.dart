import 'package:flutter/foundation.dart';
import '../models/book.dart';

class CartController extends ChangeNotifier {
  final Map<String, int> _qtyByBookId = {};
  final Map<String, Book> _bookById = {};
  Map<String, int> get qtyByBookId => Map.unmodifiable(_qtyByBookId);
  Map<String, Book> get bookById => Map.unmodifiable(_bookById);


  List<MapEntry<Book, int>> get items =>
      _qtyByBookId.entries
          .where((e) => _bookById.containsKey(e.key))
          .map((e) => MapEntry(_bookById[e.key]!, e.value))
          .toList();

  int get totalQty =>
      _qtyByBookId.values.fold(0, (sum, qty) => sum + qty);

  void add(Book book) {
    _bookById[book.id] = book;
    _qtyByBookId[book.id] = (_qtyByBookId[book.id] ?? 0) + 1;
    notifyListeners();
  }
  void increase(String bookId) {
    if (_qtyByBookId.containsKey(bookId)) {
      _qtyByBookId[bookId] = _qtyByBookId[bookId]! + 1;
      notifyListeners();
    }
  }

  void decrease(String bookId) {
    if (!_qtyByBookId.containsKey(bookId)) return;

    if (_qtyByBookId[bookId]! > 1) {
      _qtyByBookId[bookId] = _qtyByBookId[bookId]! - 1;
    } else {
      _qtyByBookId.remove(bookId);
      _bookById.remove(bookId);
    }
    notifyListeners();
  }
  double get totalPrice => _qtyByBookId.entries.fold(0.0, (sum, e) {
    final book = _bookById[e.key];
    final price = (book?.price ?? 0).toDouble();
    return sum + price * e.value;
  });

  void remove(String bookId) {
    _qtyByBookId.remove(bookId);
    _bookById.remove(bookId);
    notifyListeners();
  }

  void clear() {
    _qtyByBookId.clear();
    _bookById.clear();
    notifyListeners();
  }
}

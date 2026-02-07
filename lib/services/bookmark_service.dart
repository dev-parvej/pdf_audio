import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Bookmark {
  final String pdfPath;
  final String pdfName;
  final int pageNumber;
  final DateTime timestamp;

  Bookmark({
    required this.pdfPath,
    required this.pdfName,
    required this.pageNumber,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'pdfPath': pdfPath,
        'pdfName': pdfName,
        'pageNumber': pageNumber,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
        pdfPath: json['pdfPath'],
        pdfName: json['pdfName'],
        pageNumber: json['pageNumber'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}

class BookmarkService {
  static const String _bookmarksKey = 'pdf_bookmarks';
  static const String _lastPositionKey = 'last_position_';

  Future<void> saveBookmark(Bookmark bookmark) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = await getBookmarks();

    // Remove existing bookmark for the same PDF if exists
    bookmarks.removeWhere((b) => b.pdfPath == bookmark.pdfPath);
    bookmarks.add(bookmark);

    final jsonList = bookmarks.map((b) => b.toJson()).toList();
    await prefs.setString(_bookmarksKey, jsonEncode(jsonList));
  }

  Future<List<Bookmark>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_bookmarksKey);

    if (jsonString == null) return [];

    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => Bookmark.fromJson(json)).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<Bookmark?> getBookmarkForPdf(String pdfPath) async {
    final bookmarks = await getBookmarks();
    try {
      return bookmarks.firstWhere((b) => b.pdfPath == pdfPath);
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteBookmark(String pdfPath) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = await getBookmarks();

    bookmarks.removeWhere((b) => b.pdfPath == pdfPath);

    final jsonList = bookmarks.map((b) => b.toJson()).toList();
    await prefs.setString(_bookmarksKey, jsonEncode(jsonList));
  }

  Future<void> saveLastPosition(String pdfPath, int pageNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _lastPositionKey + _hashPath(pdfPath);
    await prefs.setInt(key, pageNumber);
  }

  Future<int?> getLastPosition(String pdfPath) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _lastPositionKey + _hashPath(pdfPath);
    return prefs.getInt(key);
  }

  String _hashPath(String path) {
    return path.hashCode.toString();
  }
}

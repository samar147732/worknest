import 'package:cloud_firestore/cloud_firestore.dart';

class IdeaModel {
  final String id;
  final String author; // 🔥 contiendra maintenant le NOM
  final String category;
  final String title;
  final String text;
  final int likes;
  final List<Map<String, dynamic>> comments;
  final DateTime date;

  IdeaModel({
    required this.id,
    required this.author,
    required this.category,
    required this.title,
    required this.text,
    required this.likes,
    required this.comments,
    required this.date,
  });

  factory IdeaModel.fromMap(String id, Map<String, dynamic> data) {
    return IdeaModel(
      id: id,
      author: data['authorName'] ?? '', // 🔥 CHANGÉ ICI
      category: data['category'] ?? '',
      title: data['title'] ?? '',
      text: data['text'] ?? '',
      likes: (data['likes'] ?? 0) is num
          ? (data['likes'] ?? 0).toInt()
          : 0,
      comments: List<Map<String, dynamic>>.from(
        data['comments'] ?? [],
      ),
      date: data['date'] != null
          ? (data['date'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  static Stream<List<IdeaModel>> getIdeas() {
    return FirebaseFirestore.instance
        .collection('ideas')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IdeaModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  static Future<void> addIdea({
    required String authorName, // 🔥 CHANGÉ
    required String category,
    required String title,
    required String text,
  }) async {
    await FirebaseFirestore.instance.collection('ideas').add({
      'authorName': authorName, // 🔥 CHANGÉ
      'category': category,
      'title': title,
      'text': text,
      'likes': 0,
      'comments': [],
      'date': Timestamp.now(),
    });
  }

  static Future<void> likeIdea(String id) async {
    await FirebaseFirestore.instance
        .collection('ideas')
        .doc(id)
        .update({
      'likes': FieldValue.increment(1),
    });
  }

  static Future<void> addComment({
    required String ideaId,
    required String authorName, // 🔥 CHANGÉ
    required String text,
  }) async {

    final newComment = {
      'authorName': authorName,
      'text': text,
      'date': Timestamp.now(),
    };

    await FirebaseFirestore.instance
        .collection('ideas')
        .doc(ideaId)
        .update({
      'comments': FieldValue.arrayUnion([newComment]),
    });
  }
}
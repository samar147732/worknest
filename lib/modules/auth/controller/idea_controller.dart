import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/idea_model.dart';

class IdeaController {

  Stream<List<IdeaModel>> getIdeas() {
    return IdeaModel.getIdeas();
  }

  Future<void> publishIdea({
    required String uid,
    required String category,
    required String title,
    required String text,
  }) async {

    // 🔥 On récupère le nom de l'utilisateur depuis Firestore
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    final userName = userDoc.data()?['name'] ?? 'Utilisateur';

    await IdeaModel.addIdea(
      authorName: userName, // 🔥 On enregistre le NOM
      category: category,
      title: title,
      text: text,
    );
  }

  Future<void> like(String ideaId) async {
    await IdeaModel.likeIdea(ideaId);
  }

  Future<void> comment({
    required String ideaId,
    required String uid,
    required String text,
  }) async {

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    final userName = userDoc.data()?['name'] ?? 'Utilisateur';

    await IdeaModel.addComment(
      ideaId: ideaId,
      authorName: userName, // 🔥 On met le NOM
      text: text,
    );
  }
}
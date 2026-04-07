import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controller/idea_controller.dart';
import '../model/idea_model.dart';

class IdeasView extends StatefulWidget {
  final String uid;
  const IdeasView({super.key, required this.uid});

  @override
  State<IdeasView> createState() => _IdeasViewState();
}

class _IdeasViewState extends State<IdeasView> {
  final IdeaController _controller = IdeaController();

  final _titleController = TextEditingController();
  final _textController = TextEditingController();

  String _selectedCategory = 'Innovation technique';
  bool _posting = false;

  final List<String> _categories = [
    'Innovation technique',
    'Marketing',
    'Développement',
    'Culture d\'entreprise',
  ];

  Future<void> _addIdea() async {
    if (_titleController.text.isEmpty || _textController.text.isEmpty) return;

    setState(() => _posting = true);

    try {
      await _controller.publishIdea(
        uid: widget.uid,
        category: _selectedCategory,
        title: _titleController.text,
        text: _textController.text,
      );

      _titleController.clear();
      _textController.clear();
      setState(() => _selectedCategory = 'Innovation technique');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Idée publiée avec succès !')),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la publication')),
      );
    } finally {
      setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plateforme d\'idées'),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: StreamBuilder<List<IdeaModel>>(
        stream: _controller.getIdeas(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final ideas = snapshot.data!;

          final totalIdeas = ideas.length;
          final totalLikes =
              ideas.fold<int>(0, (sum, idea) => sum + idea.likes);
          final totalComments =
              ideas.fold<int>(0, (sum, idea) => sum + idea.comments.length);

          return LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Partagez vos idées innovantes avec l\'équipe',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    // Résumé
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SummaryCard('Idées totales',
                              totalIdeas.toString(),
                              color: Colors.blue.shade50,
                              icon: Icons.lightbulb),
                          const SizedBox(width: 12),
                          _SummaryCard('Likes totaux',
                              totalLikes.toString(),
                              color: Colors.green.shade50,
                              icon: Icons.thumb_up),
                          const SizedBox(width: 12),
                          _SummaryCard('Commentaires',
                              totalComments.toString(),
                              color: Colors.orange.shade50,
                              icon: Icons.comment),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Nouvelle idée
                    _buildNewIdeaCard(),

                    const SizedBox(height: 24),

                    // Liste des idées
                    ...ideas.map((idea) => _buildIdeaCard(idea)).toList(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNewIdeaCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nouvelle idée',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Titre accrocheur',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Décrivez votre idée en détail',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              items: _categories
                  .map((c) =>
                      DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() => _selectedCategory = v);
                }
              },
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _posting
                      ? null
                      : () {
                          _titleController.clear();
                          _textController.clear();
                        },
                  child: const Text('Annuler'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _posting ? null : _addIdea,
                  child: _posting
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Publier'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildIdeaCard(IdeaModel idea) {
    final commentController = TextEditingController();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Auteur + catégorie + date
            Row(
              children: [
                CircleAvatar(
                  child: Text(
                    idea.author.isNotEmpty
                        ? idea.author[0].toUpperCase()
                        : '?',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(idea.author,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      Text(idea.category),
                    ],
                  ),
                ),
                Text(DateFormat('d MMM yyyy', 'fr')
                    .format(idea.date)),
              ],
            ),
            const SizedBox(height: 12),

            Text(idea.title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            const SizedBox(height: 6),
            Text(idea.text),
            const SizedBox(height: 12),

            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.thumb_up),
                  onPressed: () =>
                      _controller.like(idea.id),
                ),
                Text('${idea.likes} like(s)'),
                const SizedBox(width: 16),
                Text('${idea.comments.length} commentaire(s)'),
              ],
            ),
            const SizedBox(height: 8),

            if (idea.comments.isNotEmpty)
              ConstrainedBox(
                constraints:
                    const BoxConstraints(maxHeight: 150),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: idea.comments.length,
                  itemBuilder: (context, i) {
                    final c = idea.comments[i];
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: 4),
                      child: Text(
                          '${c['authorName']}: ${c['text']}'),
                    );
                  },
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: commentController,
                    decoration: const InputDecoration(
                      hintText:
                          'Ajouter un commentaire...',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    if (commentController.text.isEmpty)
                      return;

                    _controller.comment(
                      ideaId: idea.id,
                      uid: widget.uid,
                      text: commentController.text,
                    );

                    commentController.clear();
                  },
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryCard(
    this.title,
    this.value, {
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      elevation: 2,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title,
                style:
                    const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

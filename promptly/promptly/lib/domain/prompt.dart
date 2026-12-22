class Prompt {
  final String id, title, description, category, image, prompt;
  final List<String> tags;
  final int likes, copies;
  Prompt.fromJson(Map<String, dynamic> j)
      : id = j['id'], title = j['title'], description = j['description'],
        category = j['category'], image = j['image'], prompt = j['prompt'],
        tags = List<String>.from(j['tags']), likes = j['likes'], copies = j['copies'];

  bool matches(String q) => [title, category, ...tags]
      .any((s) => s.toLowerCase().contains(q.trim().toLowerCase()));
}

abstract class PromptRepository {
  Future<List<Prompt>> prompts();
}

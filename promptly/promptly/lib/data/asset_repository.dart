import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/prompt.dart';

class AssetPromptRepository implements PromptRepository {
  @override
  Future<List<Prompt>> prompts() async {
    final raw = await rootBundle.loadString('assets/data/prompts.json');
    return [for (final j in jsonDecode(raw)) Prompt.fromJson(j)];
  }
}

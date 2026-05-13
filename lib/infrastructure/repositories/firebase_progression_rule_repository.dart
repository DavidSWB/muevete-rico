import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/progression_rule.dart';
import '../../domain/repositories/progression_rule_repository.dart';

class FirebaseProgressionRuleRepository implements ProgressionRuleRepository {
  FirebaseProgressionRuleRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<ProgressionRule>> getRules() async {
    final snapshot = await _firestore.collection('progression_rules').get();
    return snapshot.docs
        .map((doc) => ProgressionRule.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }
}

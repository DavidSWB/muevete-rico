import '../entities/progression_rule.dart';

abstract class ProgressionRuleRepository {
  Future<List<ProgressionRule>> getRules();
}

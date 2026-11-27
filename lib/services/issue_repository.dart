import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/issue.dart';
import 'auth_service.dart';

/// Local issue storage using shared_preferences.
/// Replaces Cloud Firestore + Firebase Storage.
class IssueRepository {
  IssueRepository._();
  static final IssueRepository instance = IssueRepository._();
  factory IssueRepository() => instance;

  static const _key = 'issues';

  late SharedPreferences _prefs;
  List<CampusIssue> _issues = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_key);
    if (raw != null) {
      _issues = (jsonDecode(raw) as List)
          .map((item) => CampusIssue.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
    }
  }

  List<CampusIssue> _snapshot() {
    final copy = [..._issues];
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

  /// Emits the current list immediately, then again after every change.
  Stream<List<CampusIssue>> watchAll() async* {
    yield _snapshot();
    await for (final _ in _changes.stream) {
      yield _snapshot();
    }
  }

  Stream<List<CampusIssue>> watchMine() {
    final uid = AuthService().currentUser.value?.id;
    return watchAll().map(
      (list) => list.where((issue) => issue.reporterId == uid).toList(),
    );
  }

  Future<void> submit({
    required String category,
    required String location,
    required String description,
    String? photoPath,
  }) async {
    final now = DateTime.now();
    final issue = CampusIssue(
      id: now.microsecondsSinceEpoch.toString(),
      reporterId: AuthService().currentUser.value?.id ?? '',
      category: category,
      location: location.trim(),
      description: description.trim(),
      photoPath: photoPath,
      status: IssueStatus.pending,
      createdAt: now,
    );
    _issues = [..._issues, issue];
    await _save();
  }

  Future<void> assign(String issueId, String technician) {
    return _update(
      issueId,
      (issue) => issue.copyWith(
        assignedTo: technician.trim(),
        status: IssueStatus.inProgress,
      ),
    );
  }

  Future<void> updateStatus(String issueId, IssueStatus status) {
    return _update(issueId, (issue) => issue.copyWith(status: status));
  }

  Future<void> _update(String issueId, CampusIssue Function(CampusIssue) change) {
    _issues = [
      for (final issue in _issues) issue.id == issueId ? change(issue) : issue,
    ];
    return _save();
  }

  Future<void> _save() async {
    _changes.add(null);
    await _prefs.setString(
      _key,
      jsonEncode(_issues.map((issue) => issue.toMap()).toList()),
    );
  }
}

enum IssueStatus { pending, inProgress, resolved }

class CampusIssue {
  const CampusIssue({
    required this.id,
    required this.reporterId,
    required this.category,
    required this.location,
    required this.description,
    required this.status,
    required this.createdAt,
    this.photoPath,
    this.assignedTo,
  });

  final String id;
  final String reporterId;
  final String category;
  final String location;
  final String description;
  final IssueStatus status;
  final DateTime createdAt;
  final String? photoPath;
  final String? assignedTo;

  String get title => switch (category) {
        'Electrical' => 'Electrical issue',
        'Plumbing' => 'Plumbing issue',
        'Wi-Fi' => 'Wi-Fi connection issue',
        'Furniture' => 'Damaged furniture',
        _ => 'Campus facility issue',
      };

  CampusIssue copyWith({IssueStatus? status, String? assignedTo}) {
    return CampusIssue(
      id: id,
      reporterId: reporterId,
      category: category,
      location: location,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
      photoPath: photoPath,
      assignedTo: assignedTo ?? this.assignedTo,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'reporterId': reporterId,
        'category': category,
        'location': location,
        'description': description,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'photoPath': photoPath,
        'assignedTo': assignedTo,
      };

  factory CampusIssue.fromMap(Map<String, dynamic> data) {
    final rawStatus = data['status'] as String? ?? 'pending';
    return CampusIssue(
      id: data['id'] as String? ?? '',
      reporterId: data['reporterId'] as String? ?? '',
      category: data['category'] as String? ?? 'Other',
      location: data['location'] as String? ?? '',
      description: data['description'] as String? ?? '',
      photoPath: data['photoPath'] as String?,
      assignedTo: data['assignedTo'] as String?,
      status: IssueStatus.values.firstWhere(
        (value) => value.name == rawStatus,
        orElse: () => IssueStatus.pending,
      ),
      createdAt: DateTime.tryParse(data['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

extension IssueStatusLabel on IssueStatus {
  String get label => switch (this) {
        IssueStatus.pending => 'Pending',
        IssueStatus.inProgress => 'In Progress',
        IssueStatus.resolved => 'Resolved',
      };
}

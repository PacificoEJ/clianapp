class Issue {
  final int id;
  final String title;
  final String description;
  final String computerIdentifier;
  final String status;
  final String reportedByUsername;
  final String? assignedToUsername;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Issue({
    required this.id,
    required this.title,
    required this.description,
    required this.computerIdentifier,
    required this.status,
    required this.reportedByUsername,
    this.assignedToUsername,
    required this.createdAt,
    this.updatedAt,
  });

  factory Issue.fromJson(Map<String, dynamic> json) {
    return Issue(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      computerIdentifier: json['computerIdentifier'] as String? ?? '',
      status: json['status'] as String? ?? 'Open',
      reportedByUsername: json['reportedByUsername'] as String? ?? 'Unknown',
      assignedToUsername: json['assignedToUsername'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }
}

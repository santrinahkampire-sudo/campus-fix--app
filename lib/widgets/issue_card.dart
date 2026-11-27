import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/issue.dart';

class IssueCard extends StatelessWidget {
  const IssueCard({super.key, required this.issue, this.actions});
  final CampusIssue issue;
  final Widget? actions;

  Color _statusColor() => switch (issue.status) {
        IssueStatus.pending => const Color(0xFFEAA900),
        IssueStatus.inProgress => const Color(0xFF1687D9),
        IssueStatus.resolved => const Color(0xFF159D68),
      };

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFDDE5EE))),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Expanded(child: Text('${DateFormat('dd MMM').format(issue.createdAt).toUpperCase()} · #${issue.id.substring(issue.id.length > 6 ? issue.id.length - 6 : 0)}', style: const TextStyle(fontSize: 10, color: Color(0xFF7B8794), fontWeight: FontWeight.w700))), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: color.withAlpha(31), borderRadius: BorderRadius.circular(20)), child: Text(issue.status.label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w800)))]),
            const SizedBox(height: 12),
            Text(issue.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 7),
            Row(children: [const Icon(Icons.location_on_outlined, size: 15, color: Color(0xFF718096)), const SizedBox(width: 4), Expanded(child: Text(issue.location, style: const TextStyle(fontSize: 12, color: Color(0xFF718096))))]),
            if (issue.photoPath != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(issue.photoPath!),
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                ),
              ),
            ],
            if (issue.assignedTo != null) ...[const SizedBox(height: 5), Text('Assigned to ${issue.assignedTo}', style: const TextStyle(fontSize: 12, color: Color(0xFF718096)))],
            if (actions != null) ...[const SizedBox(height: 14), actions!],
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../models/issue.dart';
import '../services/auth_service.dart';
import '../services/issue_repository.dart';
import '../widgets/issue_card.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});
  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  IssueStatus? _filter;
  final _repository = IssueRepository();
  late final Stream<List<CampusIssue>> _issues = _repository.watchAll();

  Future<void> _assign(CampusIssue issue) async {
    final controller = TextEditingController(text: issue.assignedTo);
    final technician = await showDialog<String>(context: context, builder: (context) => AlertDialog(title: const Text('Assign technician'), content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(labelText: 'Technician name')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Assign'))]));
    controller.dispose();
    if (technician != null && technician.trim().isNotEmpty) await _repository.assign(issue.id, technician);
  }

  Future<void> _update(CampusIssue issue) async {
    final status = await showModalBottomSheet<IssueStatus>(context: context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [const ListTile(title: Text('Update status', style: TextStyle(fontWeight: FontWeight.w800))), ...IssueStatus.values.map((value) => RadioListTile<IssueStatus>(value: value, groupValue: issue.status, title: Text(value.label), onChanged: (selected) => Navigator.pop(context, selected)))])));
    if (status != null) await _repository.updateStatus(issue.id, status);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('CAMPUS OPERATIONS', style: TextStyle(fontSize: 10, color: Color(0xFF0E6DE5), fontWeight: FontWeight.w800, letterSpacing: 1.3)), Text('Good morning', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))]), actions: [IconButton(onPressed: () => AuthService().signOut(), icon: const Icon(Icons.logout), tooltip: 'Log out')]),
      body: StreamBuilder<List<CampusIssue>>(
        stream: _issues,
        builder: (context, snapshot) {
          final all = snapshot.data ?? [];
          final issues = _filter == null ? all : all.where((issue) => issue.status == _filter).toList();
          int count(IssueStatus status) => all.where((issue) => issue.status == status).length;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text('Issue dashboard', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              const Text('Review and manage incoming reports.', style: TextStyle(color: Color(0xFF718096))),
              const SizedBox(height: 18),
              Row(children: [Expanded(child: _Metric(value: count(IssueStatus.pending), label: 'Pending')), Expanded(child: _Metric(value: count(IssueStatus.inProgress), label: 'In progress')), Expanded(child: _Metric(value: count(IssueStatus.resolved), label: 'Resolved'))]),
              const SizedBox(height: 18),
              SingleChildScrollView(scrollDirection: Axis.horizontal, child: SegmentedButton<IssueStatus?>(segments: const [ButtonSegment(value: null, label: Text('All')), ButtonSegment(value: IssueStatus.pending, label: Text('Pending')), ButtonSegment(value: IssueStatus.inProgress, label: Text('In Progress')), ButtonSegment(value: IssueStatus.resolved, label: Text('Resolved'))], selected: {_filter}, onSelectionChanged: (value) => setState(() => _filter = value.first), showSelectedIcon: false)),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
              else if (issues.isEmpty) const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No reports in this status.')))
              else ...issues.map((issue) => Padding(padding: const EdgeInsets.only(bottom: 12), child: IssueCard(issue: issue, actions: Row(children: [Expanded(child: OutlinedButton(onPressed: () => _assign(issue), child: const Text('Assign'))), const SizedBox(width: 8), Expanded(child: FilledButton(onPressed: () => _update(issue), child: const Text('Update status')))])))),
            ],
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final int value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 16), decoration: const BoxDecoration(color: Colors.white, border: Border.symmetric(horizontal: BorderSide(color: Color(0xFFDDE5EE)))), child: Column(children: [Text('$value', style: const TextStyle(color: Color(0xFF0E6DE5), fontSize: 22, fontWeight: FontWeight.w800)), Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF718096)))]));
}
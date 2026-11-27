import 'package:flutter/material.dart';
import '../models/issue.dart';
import '../services/auth_service.dart';
import '../services/issue_repository.dart';
import '../widgets/brand_header.dart';
import '../widgets/issue_card.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key, required this.onNewReport});
  final VoidCallback onNewReport;
  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  String _search = '';
  late final Stream<List<CampusIssue>> _issues = IssueRepository().watchMine();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const BrandHeader(compact: true), actions: [IconButton(onPressed: () => AuthService().signOut(), icon: const Icon(Icons.logout), tooltip: 'Log out')]),
      body: StreamBuilder<List<CampusIssue>>(
        stream: _issues,
        builder: (context, snapshot) {
          final issues = (snapshot.data ?? <CampusIssue>[]).where((issue) => '${issue.title} ${issue.location}'.toLowerCase().contains(_search.toLowerCase())).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('YOUR ACTIVITY', style: TextStyle(color: Color(0xFF0E6DE5), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              const Text('My reports', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const Text('Track your submitted campus issues.', style: TextStyle(color: Color(0xFF718096))),
              const SizedBox(height: 22),
              TextField(onChanged: (value) => setState(() => _search = value), decoration: const InputDecoration(hintText: 'Search your reports', prefixIcon: Icon(Icons.search))),
              const SizedBox(height: 18),
              Row(children: [Text('${issues.length} reports', style: const TextStyle(fontWeight: FontWeight.w700)), const Spacer(), TextButton.icon(onPressed: widget.onNewReport, icon: const Icon(Icons.add, size: 17), label: const Text('New report'))]),
              if (snapshot.connectionState == ConnectionState.waiting) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
              else if (issues.isEmpty) const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No reports found.')))
              else ...issues.map((issue) => Padding(padding: const EdgeInsets.only(bottom: 12), child: IssueCard(issue: issue))),
            ],
          );
        },
      ),
    );
  }
}
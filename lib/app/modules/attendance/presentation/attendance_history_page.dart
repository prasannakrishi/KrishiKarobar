import 'package:flutter/material.dart';
import '../../../../utils/helper/nepali_date_time.dart';
import '../data/attendance_repository.dart';

class AttendanceHistoryPage extends StatefulWidget {
  const AttendanceHistoryPage({super.key, required this.repository});
  final AttendanceRepository repository;

  @override
  State<AttendanceHistoryPage> createState() => _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends State<AttendanceHistoryPage> {
  late Future<List<AttendanceHistoryItem>> _history;

  @override
  void initState() {
    super.initState();
    _history = widget.repository.getHistory();
  }

  Future<void> _refresh() async {
    final next = widget.repository.getHistory();
    setState(() => _history = next);
    await next;
  }

  String _date(DateTime date) => formatNepaliDate(date, pattern: 'yyyy MMMM dd');

  String _status(String value) => switch (value) {
    'present' => 'Present',
    'half_day' => 'Half Day',
    'absent' => 'Absent',
    _ => value,
  };

  Color _statusColor(BuildContext context, String value) => switch (value) {
    'present' => Colors.green,
    'half_day' => Colors.orange,
    'absent' => Theme.of(context).colorScheme.error,
    _ => Theme.of(context).colorScheme.outline,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Attendance History')),
    body: FutureBuilder<List<AttendanceHistoryItem>>(
      future: _history,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text('Could not load history\n${snapshot.error}', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _refresh, child: const Text('Retry')),
            ]),
          ));
        }
        final entries = snapshot.data ?? [];
        if (entries.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(children: const [
              SizedBox(height: 150),
              Icon(Icons.history, size: 52),
              SizedBox(height: 12),
              Center(child: Text('No attendance history yet')),
              SizedBox(height: 6),
              Center(child: Text('Recorded attendance from the last 90 days will appear here.')),
            ]),
          );
        }
        return DefaultTabController(length: 2, child: Column(children: [
          const Material(
            child: TabBar(tabs: [
              Tab(text: 'By Day', icon: Icon(Icons.calendar_view_day_outlined)),
              Tab(text: 'By Worker', icon: Icon(Icons.people_outline)),
            ]),
          ),
          Expanded(child: TabBarView(children: [
            _buildByDay(context, entries),
            _buildByWorker(context, entries),
          ])),
        ]));
      },
    ),
  );

  Widget _buildByDay(BuildContext context, List<AttendanceHistoryItem> entries) {
    final grouped = <String, List<AttendanceHistoryItem>>{};
    for (final entry in entries) {
      final day = DateTime(entry.workDate.year, entry.workDate.month, entry.workDate.day);
      grouped.putIfAbsent(day.toIso8601String(), () => []).add(entry);
    }
    final days = grouped.values.toList();
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final dayEntries = days[index];
          final date = dayEntries.first.workDate;
          final present = dayEntries.where((e) => e.status == 'present').length;
          final half = dayEntries.where((e) => e.status == 'half_day').length;
          final absent = dayEntries.where((e) => e.status == 'absent').length;
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              leading: const CircleAvatar(child: Icon(Icons.calendar_today_outlined)),
              title: Text(_date(date), style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${dayEntries.length} workers • $present present • $half half day • $absent absent'),
              children: dayEntries.map((entry) => ListTile(
                dense: true,
                title: Text(entry.workerName),
                subtitle: entry.note == null || entry.note!.isEmpty ? null : Text(entry.note!),
                trailing: Text(_status(entry.status), style: TextStyle(
                  color: _statusColor(context, entry.status),
                  fontWeight: FontWeight.w600,
                )),
              )).toList(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildByWorker(BuildContext context, List<AttendanceHistoryItem> entries) {
    final grouped = <String, List<AttendanceHistoryItem>>{};
    for (final entry in entries) {
      grouped.putIfAbsent(entry.partyId, () => []).add(entry);
    }
    final workers = grouped.values.toList()
      ..sort((a, b) => a.first.workerName.toLowerCase().compareTo(b.first.workerName.toLowerCase()));
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: workers.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final workerEntries = workers[index];
          final present = workerEntries.where((e) => e.status == 'present').length;
          final half = workerEntries.where((e) => e.status == 'half_day').length;
          final absent = workerEntries.where((e) => e.status == 'absent').length;
          return ExpansionTile(
            leading: CircleAvatar(child: Text(workerEntries.first.workerName.isEmpty ? '?' : workerEntries.first.workerName[0].toUpperCase())),
            title: Text(workerEntries.first.workerName),
            subtitle: Text('${workerEntries.length} marked • $present present • $half half day • $absent absent'),
            children: workerEntries.map((entry) => ListTile(
              dense: true,
              title: Text(_date(entry.workDate)),
              subtitle: entry.note == null || entry.note!.isEmpty ? null : Text(entry.note!),
              trailing: Text(_status(entry.status), style: TextStyle(
                color: _statusColor(context, entry.status),
                fontWeight: FontWeight.w600,
              )),
            )).toList(),
          );
        },
      ),
    );
  }
}

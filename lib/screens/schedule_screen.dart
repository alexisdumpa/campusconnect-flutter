import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../models/schedule.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String? _error;
  ScheduleData? _schedule;
  TabController? _tabController;

  // Added this to hold the days so the UI doesn't crash on empty lists
  List<DaySchedule> _displaySchedule = [];

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await ApiService().getSchedule();

      if (!mounted) return;

      setState(() {
        _schedule = data;

        // If Laravel sends an empty list, create a fake 7-day week so the TabController doesn't crash
        _displaySchedule = data.weeklySchedule.isEmpty
            ? [
                "Monday",
                "Tuesday",
                "Wednesday",
                "Thursday",
                "Friday",
                "Saturday",
                "Sunday"
              ].map((day) => DaySchedule(day: day, classes: [])).toList()
            : data.weeklySchedule;

        _isLoading = false;
        _tabController?.dispose();
        _tabController = TabController(
          length: _displaySchedule.length,
          vsync: this,
          initialIndex: _getTodayIndex(_displaySchedule),
        );
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.response?.data["message"] ?? "Could not load schedule.";
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = "Data parsing error: $e";
        _isLoading = false;
      });
    }
  }

  int _getTodayIndex(List<DaySchedule> days) {
    final today = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday"
    ][DateTime.now().weekday - 1];

    final idx = days.indexWhere((d) => d.day == today);
    return idx == -1 ? 0 : idx;
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: _loadSchedule,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (_schedule == null || _tabController == null) {
      return const Center(child: Text("No schedule data."));
    }

    final summary = _schedule!.summary;

    return Scaffold(
      appBar: AppBar(
        title: Text("Schedule - ${_schedule!.student["name"]}"),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _displaySchedule
              .map((d) => Tab(text: d.day.substring(0, 3)))
              .toList(),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.blue.shade50,
            width: double.infinity,
            child: Text(
              "${summary["total_subjects"]} subjects · "
              "${summary["total_units"]} units · "
              "${summary["school_year"]} ${summary["semester"]} Sem",
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children:
                  _displaySchedule.map((day) => _buildDayView(day)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayView(DaySchedule day) {
    if (day.classes.isEmpty) {
      return const Center(child: Text("No classes on this day."));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: day.classes.length,
      itemBuilder: (ctx, i) {
        final c = day.classes[i];
        final code = (c["subject_code"] as String? ?? "??");
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              child: Text(code.length >= 2 ? code.substring(0, 2) : code),
            ),
            title: Text(c["subject_name"] as String? ?? code),
            subtitle: Text(
                "${c["room"] ?? ""} · ${c["time_start"] ?? ""}-${c["time_end"] ?? ""}"),
            trailing: Text(c["instructor"] as String? ?? ""),
          ),
        );
      },
    );
  }
}

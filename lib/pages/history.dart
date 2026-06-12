import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database.dart';

const _ink = Color(0xFF1A1A2E);
const _rust = Color(0xFFD45F3C);
const _stone = Color(0xFFF0ECE6);
const _slate = Color(0xFF6B7280);
const _green = Color(0xFF2D6A4F);
const _white = Colors.white;

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<Report>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _reportsFuture = DatabaseHelper.getAllReports();
    });
  }

  Future<void> _confirmDelete(Report report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Hapus Laporan?',
            style: TextStyle(
                fontFamily: 'Georgia', fontSize: 17, color: _ink)),
        content: Text(
          'Laporan "${report.title}" akan dihapus permanen.',
          style: const TextStyle(fontSize: 13, color: _slate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: _slate)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true && report.id != null) {
      await DatabaseHelper.deleteReport(report.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _stone,
      appBar: AppBar(
        backgroundColor: _ink,
        foregroundColor: _white,
        elevation: 0,
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<Report>>(
        future: _reportsFuture,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: _rust));
          }
          if (snap.hasError) {
            return Center(
              child: Text('Gagal memuat: ${snap.error}',
                  style: const TextStyle(color: _slate)),
            );
          }

          final reports = snap.data ?? [];

          if (reports.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 52, color: Colors.grey.shade300),
                  const SizedBox(height: 14),
                  const Text('Belum ada laporan',
                      style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 17,
                          color: _ink)),
                  const SizedBox(height: 6),
                  const Text('Laporan yang dikirim akan muncul di sini.',
                      style: TextStyle(fontSize: 13, color: _slate)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: _rust,
            onRefresh: () async => _load(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              itemCount: reports.length,
              itemBuilder: (_, i) => _ReportCard(
                report: reports[i],
                index: i,
                onDelete: () => _confirmDelete(reports[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final Report report;
  final int index;
  final VoidCallback onDelete;
  const _ReportCard(
      {required this.report, required this.index, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('d MMM yyyy, HH:mm', 'id').format(report.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (report.imagePath != null)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
              child: Image.file(
                File(report.imagePath!),
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 80,
                  color: Colors.grey.shade100,
                  child: Center(
                    child: Icon(Icons.broken_image_outlined,
                        color: Colors.grey.shade300, size: 28),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: _rust.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _rust),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        report.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                          height: 1.3,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onDelete,
                      child: const Icon(Icons.delete_outline,
                          size: 18, color: _slate),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  report.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, color: _slate, height: 1.5),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 12, color: _green),
                    const SizedBox(width: 3),
                    Text(
                      '${report.latitude.toStringAsFixed(4)}, ${report.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(
                          fontSize: 11,
                          color: _green,
                          fontWeight: FontWeight.w500),
                    ),
                    const Spacer(),
                    Text(dateStr,
                        style: const TextStyle(fontSize: 11, color: _slate)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
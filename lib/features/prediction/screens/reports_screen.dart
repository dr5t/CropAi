import 'dart:io' as io show File;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';
import 'package:universal_html/html.dart' as html;
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedSeason = 'Kharif 2024';
  bool _isExporting = false;
  final _seasons = ['Kharif 2024', 'Rabi 2023', 'Kharif 2023', 'Rabi 2022'];

  final _reports = [
    {
      'farm': 'North Field',
      'crop': '🌾 Wheat',
      'season': 'Rabi 2023',
      'area': '4.5 acres',
      'yield': '8.3 tons',
      'quintals': '83.0 qtl',
      'profit': '₹1.24L',
      'risk': 'Low',
    },
    {
      'farm': 'South Field',
      'crop': '🍚 Rice',
      'season': 'Kharif 2024',
      'area': '2.0 acres',
      'yield': '4.9 tons',
      'quintals': '49.0 qtl',
      'profit': '₹0.64L',
      'risk': 'Medium',
    },
  ];

  Future<void> _exportReport(String format) async {
    setState(() => _isExporting = true);
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'CropAI_Report_${_selectedSeason}_$timestamp.${format.toLowerCase()}';
      List<int> bytes = [];

      if (format == 'PDF') {
        final pdf = pw.Document();
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('CropAI Yield Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 10),
                  pw.Text('Season: $_selectedSeason', style: const pw.TextStyle(fontSize: 16)),
                  pw.SizedBox(height: 20),
                  pw.Divider(),
                  pw.SizedBox(height: 20),
                  ..._reports.map((r) => pw.Container(
                        margin: const pw.EdgeInsets.only(bottom: 20),
                        padding: const pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey)),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Farm: ${r['farm']} - ${r['crop']} (${r['area']})', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                            pw.SizedBox(height: 8),
                            pw.Text('Yield: ${r['yield']} | ${r['quintals']}'),
                            pw.Text('Estimated Profit: ${r['profit']}'),
                            pw.Text('Risk Level: ${r['risk']}'),
                          ],
                        ),
                      )),
                ],
              );
            },
          ),
        );
        bytes = await pdf.save();
      } else {
        // Text / Doc Export
        final buffer = StringBuffer();
        buffer.writeln('CropAI Yield Report\n');
        buffer.writeln('Season: $_selectedSeason\n');
        buffer.writeln('----------------------------------------\n');
        for (var r in _reports) {
          buffer.writeln('Farm: ${r['farm']} - ${r['crop']} (${r['area']})');
          buffer.writeln('Yield: ${r['yield']} | ${r['quintals']}');
          buffer.writeln('Estimated Profit: ${r['profit']}');
          buffer.writeln('Risk Level: ${r['risk']}');
          buffer.writeln('\n----------------------------------------\n');
        }
        bytes = utf8.encode(buffer.toString());
      }
      
      if (kIsWeb) {
        final blob = html.Blob([bytes], format == 'PDF' ? 'application/pdf' : 'text/plain');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final file = io.File('${dir.path}/$fileName');
        
        await file.writeAsBytes(bytes);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Report saved as $format Successfully!'),
              backgroundColor: AppColors.success,
              action: SnackBarAction(
                label: 'OPEN',
                textColor: Theme.of(context).colorScheme.onSurface,
                onPressed: () => OpenFilex.open(file.path),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
    setState(() => _isExporting = false);
  }

  void _showDownloadOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AppBackground(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            color: AppColors.bgDark2,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Export Report As...', style: TextStyle(fontFamily: 'Poppins', fontSize: 18, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.danger),
                title: Text('PDF Document (.pdf)', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                onTap: () {
                  Navigator.pop(ctx);
                  _exportReport('PDF');
                },
              ),
              ListTile(
                leading: const Icon(Icons.description_rounded, color: AppColors.info),
                title: Text('Text Document (.txt)', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                onTap: () {
                  Navigator.pop(ctx);
                  _exportReport('TXT');
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Prediction Reports'),
          leading: BackButton(onPressed: () => context.go('/home')),
          actions: [
            IconButton(
              icon: _isExporting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.download_rounded),
              onPressed: _isExporting ? null : _showDownloadOptions,
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Season',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _seasons.map((s) {
                      final sel = _selectedSeason == s;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedSeason = s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.accent.withOpacity(0.2)
                                  : AppColors.glassWhite,
                              borderRadius: AppRadius.chipBR,
                              border: Border.all(
                                  color: sel ? AppColors.accent : AppColors.glassBorder),
                            ),
                            child: Text(
                              s,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: sel ? AppColors.accent : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                GlassCard(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.2),
                      AppColors.accent.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _summStat('13.2 t', 'Total Yield'),
                      ),
                      Container(width: 1, height: 50, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12)),
                      Expanded(
                        child: _summStat('132 qtl', 'In Quintals'),
                      ),
                      Container(width: 1, height: 50, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12)),
                      Expanded(
                        child: _summStat('₹1.88L', 'Est. Profit'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'Field-wise Reports',
                  icon: Icons.description_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                ..._reports.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  r['crop'] as String,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: (r['risk'] == 'Low'
                                            ? AppColors.success
                                            : AppColors.warning)
                                        .withOpacity(0.15),
                                    borderRadius: AppRadius.chipBR,
                                  ),
                                  child: Text(
                                    '${r['risk']} Risk',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: r['risk'] == 'Low'
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${r['farm']}  ·  ${r['area']}  ·  ${r['season']}',
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                              ),
                            ),
                            Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12), height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _reportStat(r['yield'] as String, 'Yield', AppColors.primary),
                                _reportStat(r['quintals'] as String, 'Quintals', AppColors.info),
                                _reportStat(r['profit'] as String, 'Profit', AppColors.accent),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: AppSpacing.md),
                AnimatedGlassButton(
                  label: _isExporting ? 'Generating...' : 'Download Report',
                  icon: _isExporting ? Icons.hourglass_top_rounded : Icons.download_rounded,
                  gradient: AppColors.accentGradient,
                  onPressed: _isExporting ? null : _showDownloadOptions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summStat(String v, String l) {
    return Column(
      children: [
        Text(v,
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface)),
        Text(l,
            style: TextStyle(
                fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
      ],
    );
  }

  Widget _reportStat(String v, String l, Color c) {
    return Column(
      children: [
        Text(v,
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c)),
        Text(l,
            style: TextStyle(
                fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
      ],
    );
  }
}

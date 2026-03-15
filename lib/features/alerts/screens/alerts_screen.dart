import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});
  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _filter = 'All';
  final _filters = ['All', 'Weather', 'Pest', 'Irrigation', 'Market'];

  final List<Map<String, dynamic>> _alerts = [
    {
      'title': 'Heavy Rainfall Warning',
      'body': 'Expect 45–60mm of rain over the next 48 hours. Delay spraying operations.',
      'type': 'Weather', 'severity': 'High', 'time': '2h ago', 'icon': '🌧️',
      'color': AppColors.info, 'isRead': false,
    },
    {
      'title': 'Brown Planthopper Risk',
      'body': 'High humidity and temperature favorable for Brown Planthopper. Inspect rice fields.',
      'type': 'Pest', 'severity': 'High', 'time': '5h ago', 'icon': '🐛',
      'color': AppColors.warning, 'isRead': false,
    },
    {
      'title': 'Irrigation Due Tomorrow',
      'body': 'North Field (Wheat) is due for irrigation. Apply 800L/acre in morning hours.',
      'type': 'Irrigation', 'severity': 'Medium', 'time': '8h ago', 'icon': '💧',
      'color': AppColors.primary, 'isRead': true,
    },
    {
      'title': 'Wheat MSP Increased',
      'body': 'Government announces wheat MSP to ₹2,275/quintal. Update profit estimates.',
      'type': 'Market', 'severity': 'Low', 'time': '1d ago', 'icon': '📈',
      'color': AppColors.success, 'isRead': true,
    },
    {
      'title': 'Heat Wave Alert',
      'body': 'Temperatures forecast above 40°C for 3 days. Increase irrigation frequency.',
      'type': 'Weather', 'severity': 'High', 'time': '1d ago', 'icon': '🌡️',
      'color': AppColors.danger, 'isRead': true,
    },
    {
      'title': 'Aphid Infestation Risk',
      'body': 'Cool nights and warm days create conditions for aphid outbreaks in mustard fields.',
      'type': 'Pest', 'severity': 'Medium', 'time': '2d ago', 'icon': '🦟',
      'color': AppColors.warning, 'isRead': true,
    },
  ];

  int get _unreadCount => _alerts.where((a) => !(a['isRead'] as bool)).length;

  Future<void> _markAllReadWithConfirm() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F2211),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Mark All as Read?',
            style: TextStyle(fontFamily: 'Poppins', color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(
          'This will mark all $_unreadCount unread alert${_unreadCount == 1 ? '' : 's'} as read.\nThe red badge will be removed.',
          style: TextStyle(fontFamily: 'Nunito', color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Poppins')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Mark All Read', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() {
        for (final a in _alerts) {
          a['isRead'] = true;
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('All alerts marked as read ✓'),
          backgroundColor: AppColors.success,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'All'
        ? _alerts
        : _alerts.where((a) => a['type'] == _filter).toList();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Alerts & Warnings'),
          leading: BackButton(onPressed: () => context.go('/home')),
          actions: [
            if (_unreadCount > 0)
              TextButton(
                onPressed: _markAllReadWithConfirm,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8, height: 8,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                    ),
                    const Text('Mark All Read',
                        style: TextStyle(color: AppColors.primary, fontFamily: 'Poppins', fontSize: 12)),
                  ],
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((f) {
                      final sel = _filter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _filter = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.primary.withOpacity(0.2)
                                  : AppColors.glassWhite,
                              borderRadius: AppRadius.chipBR,
                              border: Border.all(
                                  color: sel
                                      ? AppColors.primary
                                      : AppColors.glassBorder),
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: sel
                                    ? AppColors.primary
                                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                fontWeight: sel
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final alert = filtered[i];
                    final isUnread = !(alert['isRead'] as bool);
                    final alertIndex = _alerts.indexOf(alert);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: GestureDetector(
                        onTap: () {
                          if (!(alert['isRead'] as bool)) {
                            setState(() => _alerts[alertIndex]['isRead'] = true);
                          }
                        },
                        child: GlassCard(
                        borderColor: isUnread
                            ? (alert['color'] as Color).withOpacity(0.4)
                            : AppColors.glassBorder,
                        borderWidth: isUnread ? 1.5 : 1,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: (alert['color'] as Color)
                                    .withOpacity(0.15),
                                borderRadius: AppRadius.mediumBR,
                              ),
                              child: Text(alert['icon'] as String,
                                  style:
                                      const TextStyle(fontSize: 22)),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          alert['title'] as String,
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 13,
                                            fontWeight: isUnread
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                                      if (isUnread)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color:
                                                alert['color'] as Color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    alert['body'] as String,
                                    style: TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 12,
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3),
                                        decoration: BoxDecoration(
                                          color: (alert['color']
                                                  as Color)
                                              .withOpacity(0.15),
                                          borderRadius:
                                              AppRadius.chipBR,
                                        ),
                                        child: Text(
                                          '${alert['severity']} · ${alert['type']}',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 10,
                                            color:
                                                alert['color'] as Color,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.share_rounded, size: 18, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        constraints: const BoxConstraints(),
                                        onPressed: () async {
                                          final msg = 'CropAI Alert: ${alert['title']} - ${alert['body']}';
                                          final uri = Uri.parse('sms:?body=${Uri.encodeComponent(msg)}');
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri);
                                          } else {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open SMS.')));
                                            }
                                          }
                                        },
                                      ),
                                      const Spacer(),
                                      Text(
                                        alert['time'] as String,
                                        style: TextStyle(
                                          fontFamily: 'Nunito',
                                          fontSize: 11,
                                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            ],
                        ), 
                        ),
                      ), 
                    ); 
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

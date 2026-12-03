import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../providers/chat_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/miko_avatar.dart';

class HistoryScreen extends StatelessWidget {
  final VoidCallback onOpenChat;
  const HistoryScreen({super.key, required this.onOpenChat});

  DateTime _messageDate(ChatMessage m) {
    final ms = int.tryParse(m.id.split('_').first);
    if (ms != null) {
      return DateTime.fromMillisecondsSinceEpoch(ms);
    }
    return DateTime.now();
  }

  String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _formatDateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Hari Ini';
    if (diff == 1) return 'Kemarin';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final items = chat.messages.where((m) => m.id != 'welcome').toList();

    // Kelompokkan pesan berdasarkan tanggal (terbaru di atas)
    final Map<String, List<ChatMessage>> grouped = {};
    final Map<String, DateTime> groupDates = {};
    for (final m in items) {
      final dt = _messageDate(m);
      final key = _dateKey(dt);
      grouped.putIfAbsent(key, () => []).add(m);
      groupDates[key] = dt;
    }

    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 110),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Miko Chan',
                  style: AppTheme.bodySm(color: AppTheme.textSecondary(context)),
                ),
                Text(
                  'History',
                  style: AppTheme.headlineLg(color: AppTheme.textPrimary(context)),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: items.isEmpty ? null : chat.clearHistory,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (sortedKeys.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.card(context),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const MikoAvatar(size: 56),
                const SizedBox(height: 12),
                Text(
                  'Belum ada riwayat obrolan',
                  style: AppTheme.titleSm(color: AppTheme.textPrimary(context)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mulai chat dengan Miko Chan untuk menyimpan percakapan.',
                  textAlign: TextAlign.center,
                  style: AppTheme.bodySm(color: AppTheme.textSecondary(context)),
                ),
              ],
            ),
          )
        else
          ...sortedKeys.map((key) {
            final dayMessages = grouped[key]!;
            final label = _formatDateLabel(groupDates[key]!);
            final lastTime = dayMessages.last.timestamp;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.card(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    iconColor: AppTheme.textSecondary(context),
                    collapsedIconColor: AppTheme.textSecondary(context),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(30),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.calendar_today_rounded,
                        size: 20,
                        color: AppTheme.isDark(context)
                            ? AppColors.iceCyan
                            : AppColors.primary,
                      ),
                    ),
                    title: Text(
                      label,
                      style: AppTheme.titleSm(
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      '${dayMessages.length} pesan • terakhir $lastTime',
                      style: AppTheme.bodySm(
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    children: [
                      Divider(height: 1, color: AppTheme.divider(context)),
                      const SizedBox(height: 10),
                      ...dayMessages.map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (m.isUser)
                                const CircleAvatar(
                                  radius: 14,
                                  backgroundColor: AppColors.primary,
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                )
                              else
                                const MikoAvatar(size: 28),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          m.isUser ? 'Kamu' : 'Miko Chan',
                                          style: AppTheme.labelSm(
                                            color: AppTheme.isDark(context)
                                                ? AppColors.iceCyan
                                                : AppColors.primary,
                                          ),
                                        ),
                                        Text(
                                          m.timestamp,
                                          style: AppTheme.labelSm(
                                            color: AppTheme.textSecondary(
                                              context,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      m.text,
                                      style: AppTheme.bodyMd(
                                        color: AppTheme.textPrimary(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: onOpenChat,
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 16,
                          ),
                          label: const Text('Lanjutkan Chat'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.isDark(context)
                                ? AppColors.iceCyan
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

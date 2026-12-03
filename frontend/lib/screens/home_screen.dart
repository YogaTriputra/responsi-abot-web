import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/miko_avatar.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenChat;
  final ValueChanged<String> onQuickPrompt;

  const HomeScreen({
    super.key,
    required this.onOpenChat,
    required this.onQuickPrompt,
  });

  void _showFullIllustration(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(220),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Image.asset(
                  'assets/images/miko_illustration.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.midnightNavy.withAlpha(200),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = context.watch<ChatProvider>().isConnected;
    final dark = AppTheme.isDark(context);
    final accent = dark ? AppColors.iceCyan : AppColors.primary;

    final topics = [
      ('Daily Conversation', 'Sapaan santai dengan Miko Chan', 'halo'),
      ('Quick Check-in', 'Tanya kabar Miko hari ini', 'apa kabar'),
    ];

    final tags = ['21 Tahun', 'Berkebun', 'Budidaya Jamur'];

    final funFacts = [
      (
        Icons.forest_rounded,
        'Budidaya Jamur',
        'Sangat suka jamur! Punya sudut teduh khusus di rumah untuk membudidayakan jamur tiram, shiitake, dan enoki.',
      ),
      (
        Icons.eco_rounded,
        'Kebun Pekarangan',
        'Lebih suka memetik langsung sayur-sayuran dan buah-buahan segar dari taman rumahnya untuk dimasak.',
      ),
      (
        Icons.wb_sunny_outlined,
        'Ritual Pagi',
        'Selalu menyiram tanaman dan mengecek kelembapan rak jamurnya setiap pagi sebelum menemani kamu mengobrol.',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 110),
      children: [
        // Greeting + Avatar
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.iceCyan,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isConnected
                                ? AppColors.primary
                                : AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isConnected ? 'Online' : 'Offline',
                          style: AppTheme.labelSm(color: AppColors.midnightNavy),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Ohayou, Miko Chan',
                    style: AppTheme.headlineLg(
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Asisten AI pecinta kebun & budidaya jamur.',
                    style: AppTheme.bodyMd(
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const MikoAvatar(size: 84),
          ],
        ),
        const SizedBox(height: 20),

        // Start Chat CTA
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onOpenChat,
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
            label: const Text('Start Chat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: const StadiumBorder(),
              elevation: 0,
              textStyle: AppTheme.titleSm(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Biodata + Frame Ilustrasi
        Text(
          'Tentang Miko Chan',
          style: AppTheme.titleMd(color: AppTheme.textPrimary(context)),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Frame Ilustrasi Miko Chan
              GestureDetector(
                onTap: () => _showFullIllustration(context),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: accent.withAlpha(dark ? 110 : 85),
                      width: 1.6,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 220,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/miko_illustration.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.primary.withAlpha(dark ? 36 : 18),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_outlined,
                                    size: 36,
                                    color: accent,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Frame Ilustrasi Miko Chan',
                                    style: AppTheme.titleSm(
                                      color: AppTheme.textPrimary(context),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'assets/images/miko_illustration.png',
                                    style: AppTheme.bodySm(
                                      color: AppTheme.textSecondary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: AppColors.midnightNavy.withAlpha(185),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.iceCyan.withAlpha(130),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.zoom_in_rounded,
                                size: 18,
                                color: AppColors.iceCyan,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Chips Umur & Hobi
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(dark ? 55 : 22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(tag, style: AppTheme.labelSm(color: accent)),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),

              // Biodata Singkat
              Text(
                'Miko Chan adalah wanita berusia 21 tahun yang ramah dan penyayang tanaman. '
                'Pekarangan dan taman rumahnya dipenuhi tanaman hias, sayur-sayuran segar, '
                'dan buah-buahan. Makanan favoritnya adalah sup jamur shiitake hasil panen sendiri.',
                style: AppTheme.bodyMd(color: AppTheme.textPrimary(context)),
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: AppTheme.divider(context)),
              const SizedBox(height: 14),

              // Fun Facts
              Text('Fun Facts', style: AppTheme.titleSm(color: accent)),
              const SizedBox(height: 10),
              ...funFacts.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(dark ? 50 : 22),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(f.$1, size: 18, color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.$2,
                              style: AppTheme.titleSm(
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              f.$3,
                              style: AppTheme.bodySm(
                                color: AppTheme.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Quick Topics (tanpa Bot Identity)
        Text(
          'Quick Topics',
          style: AppTheme.titleMd(color: AppTheme.textPrimary(context)),
        ),
        const SizedBox(height: 12),
        ...topics.map(
          (t) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onQuickPrompt(t.$3),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.card(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.$1,
                            style: AppTheme.titleSm(
                              color: AppTheme.textPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            t.$2,
                            style: AppTheme.bodySm(
                              color: AppTheme.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, color: accent, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

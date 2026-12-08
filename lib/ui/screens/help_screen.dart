import 'package:flutter/material.dart';

import '../../core/help_content.dart';
import '../../core/theme/app_theme.dart';

/// Halaman Bantuan: daftar panduan (ketuk untuk membuka langkah) dan tips penggunaan.
/// Ringan: tanpa gambar atau animasi tambahan, daftar dibangun saat digulir.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  // Posisi item: 0 = pengantar, 1..n = topik, lalu judul tips dan isi tips.
  static const _topicStart = 1;

  @override
  Widget build(BuildContext context) {
    final topicCount = kHelpTopics.length;
    final tipsHeaderIndex = _topicStart + topicCount;
    final itemCount = tipsHeaderIndex + 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bantuan',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  'Ketuk salah satu topik untuk melihat apa yang bisa dikerjakan dan langkah-langkahnya.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.mutedOn(context),
                  ),
                ),
              );
            }
            if (index < tipsHeaderIndex) {
              return _TopicTile(topic: kHelpTopics[index - _topicStart]);
            }
            if (index == tipsHeaderIndex) {
              return Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 10),
                child: Text(
                  'Tips Penggunaan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textOn(context),
                  ),
                ),
              );
            }
            return const _TipsCard();
          },
        ),
      ),
    );
  }
}

/// Satu topik yang bisa dibuka-tutup; isi langkah hanya dibangun saat dibuka.
class _TopicTile extends StatelessWidget {
  const _TopicTile({required this.topic});

  final HelpTopic topic;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.mutedOn(context);
    final text = AppColors.textOn(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineOn(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          leading: Icon(topic.icon, color: AppColors.orange),
          title: Text(
            topic.title,
            style: TextStyle(fontWeight: FontWeight.w700, color: text),
          ),
          subtitle: Text(
            topic.summary,
            style: TextStyle(fontSize: 12.5, color: muted),
          ),
          children: [
            for (var i = 0; i < topic.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${i + 1}.',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.orangeDeep,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        topic.steps[i],
                        style: TextStyle(height: 1.35, color: text),
                      ),
                    ),
                  ],
                ),
              ),
            if (topic.tip != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.orangeSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Tips: ${topic.tip}',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: AppColors.text,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  const _TipsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceOn(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineOn(context)),
      ),
      child: Column(
        children: [
          for (final tip in kHelpTips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        height: 1.35,
                        color: AppColors.textOn(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

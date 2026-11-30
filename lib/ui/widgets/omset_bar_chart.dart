import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// Diagram batang omset; batang dengan nilai tertinggi disorot dengan warna gradien + angka.
class OmsetBarChart extends StatelessWidget {
  const OmsetBarChart({
    super.key,
    required this.labels,
    required this.values,
  });

  final List<String> labels;
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final count = math.min(labels.length, values.length);
    if (count == 0) return const SizedBox(height: 176);

    var maxValue = 0;
    for (var i = 0; i < count; i++) {
      if (values[i] > maxValue) maxValue = values[i];
    }

    return SizedBox(
      height: 176,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: _Bar(
                label: labels[i],
                value: values[i],
                fraction: maxValue <= 0
                    ? 0.0
                    : math.max(0.0, values[i] / maxValue),
                highlight: maxValue > 0 && values[i] == maxValue,
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.highlight,
  });

  final String label;
  final int value;
  final double fraction;
  final bool highlight;

  static const _maxBarHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          height: 18,
          child: highlight
              ? OverflowBox(
                  maxWidth: 80,
                  child: Text(
                    rupiahShort(value),
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.orangeDeep,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          height: math.max(4.0, _maxBarHeight * fraction),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            color: highlight ? null : AppColors.orangeSoft,
            gradient: highlight
                ? const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [AppColors.orange, AppColors.yolk],
                  )
                : null,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.clip,
          style: TextStyle(fontSize: 10.5, color: AppColors.mutedOn(context)),
        ),
      ],
    );
  }
}

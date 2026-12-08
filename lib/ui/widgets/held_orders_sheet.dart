import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction.dart';
import '../../state/app_state.dart';
import 'app_sheet.dart';

/// Daftar pesanan yang ditahan: lanjutkan atau hapus.
class HeldOrdersSheet extends StatelessWidget {
  const HeldOrdersSheet({super.key, required this.onResume});

  final ValueChanged<HeldOrder> onResume;

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Pesanan Ditahan',
      subtitle: 'Lanjutkan pesanan yang disimpan sementara',
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final orders = state.heldOrders;
          if (orders.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Tidak ada pesanan yang ditahan',
                  style: TextStyle(color: AppColors.mutedOn(context)),
                ),
              ),
            );
          }
          return Column(
            children: [
              for (final order in orders)
                _HeldRow(
                  order: order,
                  total: state.cartSubtotal(order.items),
                  onResume: () {
                    Navigator.pop(context);
                    onResume(order);
                  },
                  onDelete: () => state.removeHeldOrder(order.id),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HeldRow extends StatelessWidget {
  const _HeldRow({
    required this.order,
    required this.total,
    required this.onResume,
    required this.onDelete,
  });

  final HeldOrder order;
  final int total;
  final VoidCallback onResume;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onResume,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.orangeSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.pause_circle_rounded,
          size: 22,
          color: AppColors.orange,
        ),
      ),
      title: Text(
        order.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.textOn(context),
        ),
      ),
      subtitle: Text(
        '${order.count} item • ${rupiah(total)} • ${shortDateTime(order.createdAt)}',
      ),
      trailing: IconButton(
        tooltip: 'Hapus',
        icon: const Icon(Icons.delete_outline_rounded),
        color: AppColors.danger,
        onPressed: onDelete,
      ),
    );
  }
}

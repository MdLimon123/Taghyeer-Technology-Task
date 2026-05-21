import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:spend_arc/core/theme/app_theme.dart';
import 'package:spend_arc/core/utils/constants.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';
import 'package:intl/intl.dart';

class TransactionTile extends StatefulWidget {
  final TransactionEntity transaction;
  final VoidCallback onDelete;
  final Offset Function()? getDeletePosition;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onDelete,
    this.getDeletePosition,
  });

  @override
  State<TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<TransactionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  double _dragExtent = 0;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragExtent += details.delta.dx;
      _dragExtent = _dragExtent.clamp(-200.0, 0.0);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragExtent.abs() > 120) {
      // Delete threshold reached
      _triggerDelete();
    } else {
      // Spring back
      _springBack();
    }
  }

  void _springBack() {
    final simulation = SpringSimulation(
      const SpringDescription(mass: 1, stiffness: 400, damping: 25),
      _dragExtent,
      0, // target
      -details_velocity(),
    );

    _slideAnimation = _controller.drive(
      Tween<Offset>(
        begin: Offset(_dragExtent, 0),
        end: Offset.zero,
      ),
    );

    _controller.duration = const Duration(milliseconds: 400);
    _controller.forward(from: 0).then((_) {
      if (mounted) {
        setState(() => _dragExtent = 0);
      }
    });
  }

  double details_velocity() => 0;

  void _triggerDelete() {
    setState(() => _isDeleting = true);

    _slideAnimation = _controller.drive(
      Tween<Offset>(
        begin: Offset(_dragExtent, 0),
        end: const Offset(-400, 0),
      ),
    );

    _controller.duration = const Duration(milliseconds: 300);
    _controller.forward(from: 0).then((_) {
      widget.onDelete();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transaction;
    final isExpense = t.type == TransactionType.expense;
    final emoji = AppConstants.categoryEmojis[t.category] ?? '📌';
    final dateStr = DateFormat('MMM dd').format(t.date);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offset = _controller.isAnimating
            ? _slideAnimation.value
            : Offset(_dragExtent, 0);

        return Stack(
          children: [
            // Delete background
            Positioned.fill(
              child: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.accentColor.withOpacity(
                    (_dragExtent.abs() / 120).clamp(0.3, 1.0),
                  ),
                  size: 28,
                ),
              ),
            ),
            // Foreground tile
            GestureDetector(
              onHorizontalDragUpdate: _handleDragUpdate,
              onHorizontalDragEnd: _handleDragEnd,
              child: Transform.translate(
                offset: offset,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.bgCardLight,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Category emoji
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.bgCardLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Title + category
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.title,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${t.category} • $dateStr',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Amount
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${isExpense ? "-" : "+"}৳${t.amount.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: isExpense
                                  ? AppTheme.accentColor
                                  : AppTheme.successColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (!t.isSynced)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.warningColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Pending',
                                style: TextStyle(
                                  color: AppTheme.warningColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

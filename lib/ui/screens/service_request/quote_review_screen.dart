import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/quote_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';

class QuoteReviewScreen extends StatefulWidget {
  final Booking booking;
  final JobEstimate estimate;

  const QuoteReviewScreen({
    super.key,
    required this.booking,
    required this.estimate,
  });

  @override
  State<QuoteReviewScreen> createState() => _QuoteReviewScreenState();
}

class _QuoteReviewScreenState extends State<QuoteReviewScreen> {
  bool _isProcessing = false;

  Future<void> _handleApprove() async {
    HapticFeedback.heavyImpact();
    setState(() => _isProcessing = true);

    try {
      await AuthService.instance.bookingRepo.approveQuote(widget.booking.id, widget.estimate.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quote approved! Your service appointment is confirmed.'),
          backgroundColor: AppColors.statusGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to approve quote: $e'),
          backgroundColor: AppColors.statusRedBadgeBg,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleRequestChanges() {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('Request Quote Revision', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Explain what changes or clarifications you need:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                maxLines: 3,
                style: const TextStyle(color: AppColors.whitePrimary, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'e.g. Can we exclude the wiper blade replacement for now?',
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  filled: true,
                  fillColor: AppColors.surfaceElevated,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.whitePrimary, foregroundColor: AppColors.textDark),
              onPressed: () async {
                final feedback = noteController.text.trim();
                if (feedback.isEmpty) return;
                Navigator.pop(ctx);
                setState(() => _isProcessing = true);
                try {
                  await AuthService.instance.bookingRepo.requestQuoteChanges(widget.booking.id, widget.estimate.id, feedback);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Requested revision sent to garage.'), behavior: SnackBarBehavior.floating),
                  );
                  Navigator.pop(context, true);
                } catch (e) {
                  if (mounted) setState(() => _isProcessing = false);
                }
              },
              child: const Text('Send Request', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  void _handleReject() {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('Reject Quote', style: TextStyle(color: Colors.redAccent, fontSize: 17, fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Please tell us why you are declining this quote:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 2,
                style: const TextStyle(color: AppColors.whitePrimary, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'e.g. Estimate too high / Decided not to proceed',
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  filled: true,
                  fillColor: AppColors.surfaceElevated,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              onPressed: () async {
                final reason = reasonController.text.trim().isNotEmpty ? reasonController.text.trim() : 'Declined by customer';
                Navigator.pop(ctx);
                setState(() => _isProcessing = true);
                try {
                  await AuthService.instance.bookingRepo.rejectQuote(widget.booking.id, widget.estimate.id, reason);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Quote rejected.'), behavior: SnackBarBehavior.floating),
                  );
                  Navigator.pop(context, true);
                } catch (e) {
                  if (mounted) setState(() => _isProcessing = false);
                }
              },
              child: const Text('Confirm Decline', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final est = widget.estimate;

    return Scaffold(
      backgroundColor: AppColors.canvasDark,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.studioBackgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // 1. TOP APP BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.whitePrimary, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Itemized Service Quote',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. CONTENT
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total Highlight Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.statusGreen, width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.booking.garageName ?? 'Garage Quote',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Grand Total (Inc. GST)',
                                  style: TextStyle(color: AppColors.whitePrimary, fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            Text(
                              '₹ ${est.total.toStringAsFixed(0)}',
                              style: const TextStyle(color: AppColors.statusGreen, fontSize: 26, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),
                      const Text(
                        'Itemized Breakdown',
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),

                      // Line items list
                      ...est.items.map((item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.surfaceCardBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.canvasDark,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.itemType.toUpperCase(),
                                  style: const TextStyle(color: AppColors.statusCyan, fontSize: 10, fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                                    ),
                                    if (item.description != null && item.description!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(item.description!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      'Qty: ${item.quantity.toInt()} × ₹${item.unitPrice.toStringAsFixed(0)}',
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹ ${item.lineTotal.toStringAsFixed(0)}',
                                style: const TextStyle(color: AppColors.whitePrimary, fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 14),

                      // Totals Summary Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.surfaceCardBorder),
                        ),
                        child: Column(
                          children: [
                            _buildPriceRow('Subtotal', '₹ ${est.subtotal.toStringAsFixed(0)}'),
                            const SizedBox(height: 8),
                            _buildPriceRow('Taxes & GST (18%)', '₹ ${est.taxTotal.toStringAsFixed(0)}'),
                            const Divider(color: AppColors.surfaceCardBorder, height: 20),
                            _buildPriceRow('Total Estimate', '₹ ${est.total.toStringAsFixed(0)}', isBold: true),
                          ],
                        ),
                      ),

                      if (est.estimatedDuration != null) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, color: AppColors.textSecondary, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Estimated Service Duration: ${est.estimatedDuration}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],

                      if (est.notes != null && est.notes!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'Garage Notes: ${est.notes}',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.3),
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // 3. ACTIONS
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  border: const Border(top: BorderSide(color: AppColors.surfaceElevatedBorder)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.whitePrimary,
                          foregroundColor: AppColors.textDark,
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _isProcessing ? null : _handleApprove,
                        child: _isProcessing
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.textDark, strokeWidth: 2))
                            : const Text('Approve Quote & Confirm Booking', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.whitePrimary,
                              side: const BorderSide(color: AppColors.surfaceElevatedBorder),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              minimumSize: const Size(double.infinity, 44),
                            ),
                            onPressed: _isProcessing ? null : _handleRequestChanges,
                            child: const Text('Request Changes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              minimumSize: const Size(double.infinity, 44),
                            ),
                            onPressed: _isProcessing ? null : _handleReject,
                            child: const Text('Reject Quote', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
  }

  Widget _buildPriceRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isBold ? AppColors.whitePrimary : AppColors.textSecondary,
            fontSize: isBold ? 14 : 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isBold ? AppColors.statusGreen : AppColors.textPrimary,
            fontSize: isBold ? 16 : 13,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

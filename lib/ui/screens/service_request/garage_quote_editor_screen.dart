import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/quote_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';

class GarageQuoteEditorScreen extends StatefulWidget {
  final Booking booking;

  const GarageQuoteEditorScreen({super.key, required this.booking});

  @override
  State<GarageQuoteEditorScreen> createState() => _GarageQuoteEditorScreenState();
}

class _GarageQuoteEditorScreenState extends State<GarageQuoteEditorScreen> {
  final List<EstimateItem> _items = [];
  final TextEditingController _durationController = TextEditingController(text: '3–4 Hours');
  final TextEditingController _notesController = TextEditingController(text: 'OEM certified parts and full diagnostic included.');
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _populateDefaultQuoteItems();
  }

  @override
  void dispose() {
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateDefaultQuoteItems() {
    final sName = widget.booking.serviceName ?? 'General Service';
    if (sName.toLowerCase().contains('oil')) {
      _items.addAll([
        EstimateItem(
          id: 'item_1',
          estimateId: '',
          itemType: 'part',
          name: 'Fully Synthetic 0W-30 Engine Oil (4L)',
          quantity: 1,
          unitPrice: 2800,
          taxRate: 0.18,
          lineTotal: 2800 * 1.18,
        ),
        EstimateItem(
          id: 'item_2',
          estimateId: '',
          itemType: 'part',
          name: 'OEM Microfilter & Oil Filter Element',
          quantity: 1,
          unitPrice: 750,
          taxRate: 0.18,
          lineTotal: 750 * 1.18,
        ),
        EstimateItem(
          id: 'item_3',
          estimateId: '',
          itemType: 'labour',
          name: 'Oil Sump Drainage & Labour Charge',
          quantity: 1,
          unitPrice: 650,
          taxRate: 0.18,
          lineTotal: 650 * 1.18,
        ),
      ]);
    } else if (sName.toLowerCase().contains('brake')) {
      _items.addAll([
        EstimateItem(
          id: 'item_1',
          estimateId: '',
          itemType: 'part',
          name: 'Front Ceramic Brake Pad Set',
          quantity: 1,
          unitPrice: 3800,
          taxRate: 0.18,
          lineTotal: 3800 * 1.18,
        ),
        EstimateItem(
          id: 'item_2',
          estimateId: '',
          itemType: 'service',
          name: 'Disc Caliper Cleaning & Brake Fluid Bleed',
          quantity: 1,
          unitPrice: 950,
          taxRate: 0.18,
          lineTotal: 950 * 1.18,
        ),
      ]);
    } else {
      _items.addAll([
        EstimateItem(
          id: 'item_1',
          estimateId: '',
          itemType: 'service',
          name: '$sName Package',
          quantity: 1,
          unitPrice: 2400,
          taxRate: 0.18,
          lineTotal: 2400 * 1.18,
        ),
        EstimateItem(
          id: 'item_2',
          estimateId: '',
          itemType: 'labour',
          name: 'Multi-Point Electronic Inspection & Labour',
          quantity: 1,
          unitPrice: 850,
          taxRate: 0.18,
          lineTotal: 850 * 1.18,
        ),
      ]);
    }
  }

  double get _subtotal => _items.fold(0.0, (sum, item) => sum + (item.quantity * item.unitPrice));
  double get _taxTotal => _subtotal * 0.18;
  double get _grandTotal => _subtotal + _taxTotal;

  void _showAddItemDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '500');
    final qtyCtrl = TextEditingController(text: '1');
    String itemType = 'service';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Add Line Item to Quote', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  Row(
                    children: ['service', 'part', 'labour', 'other'].map((type) {
                      final isSel = itemType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(type.toUpperCase()),
                          selected: isSel,
                          selectedColor: AppColors.whitePrimary,
                          backgroundColor: AppColors.surfaceElevated,
                          labelStyle: TextStyle(color: isSel ? AppColors.textDark : AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w700),
                          onSelected: (_) => setSheetState(() => itemType = type),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    style: const TextStyle(color: AppColors.whitePrimary, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Item Name',
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      filled: true,
                      fillColor: AppColors.surfaceElevated,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: AppColors.whitePrimary, fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Unit Price (₹)',
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            filled: true,
                            fillColor: AppColors.surfaceElevated,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: AppColors.whitePrimary, fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Quantity',
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            filled: true,
                            fillColor: AppColors.surfaceElevated,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.whitePrimary,
                        foregroundColor: AppColors.textDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final price = double.tryParse(priceCtrl.text) ?? 500;
                        final qty = double.tryParse(qtyCtrl.text) ?? 1;
                        if (name.isEmpty) return;

                        setState(() {
                          _items.add(EstimateItem(
                            id: 'item_${DateTime.now().millisecondsSinceEpoch}',
                            estimateId: '',
                            itemType: itemType,
                            name: name,
                            quantity: qty,
                            unitPrice: price,
                            taxRate: 0.18,
                            lineTotal: qty * price * 1.18,
                          ));
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text('Add Item', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _sendQuoteToCustomer() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one line item to the quote.')),
      );
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() => _isSending = true);

    final estimate = JobEstimate(
      id: '',
      bookingId: widget.booking.id,
      garageId: widget.booking.garageId,
      version: 1,
      status: 'sent',
      subtotal: _subtotal,
      taxTotal: _taxTotal,
      total: _grandTotal,
      estimatedDuration: _durationController.text.trim(),
      notes: _notesController.text.trim(),
      sentAt: DateTime.now(),
    );

    try {
      await AuthService.instance.bookingRepo.submitGarageQuote(estimate, _items);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quote successfully sent to customer!'),
          backgroundColor: AppColors.statusGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending quote: $e'), backgroundColor: AppColors.statusRedBadgeBg),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      icon: const Icon(Icons.close_rounded, color: AppColors.whitePrimary, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Garage Quote Builder',
                          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2),
                        ),
                        Text(
                          'Set price, items & estimated duration',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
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
                      // Request Context Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.surfaceCardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Request for ${widget.booking.vehicleName ?? 'Vehicle'} (${widget.booking.vehicleReg ?? 'Reg'})',
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Customer problem: "${widget.booking.customerComplaint}"',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.3),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Itemized Line Items', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                          TextButton.icon(
                            onPressed: _showAddItemDialog,
                            icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.whitePrimary),
                            label: const Text('Add Item', style: TextStyle(color: AppColors.whitePrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      ..._items.map((it) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.surfaceCardBorder),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: AppColors.canvasDark, borderRadius: BorderRadius.circular(6)),
                                child: Text(it.itemType.toUpperCase(), style: const TextStyle(color: AppColors.statusCyan, fontSize: 9, fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(it.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                              Text('₹ ${(it.quantity * it.unitPrice).toStringAsFixed(0)}', style: const TextStyle(color: AppColors.whitePrimary, fontSize: 13, fontWeight: FontWeight.w700)),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textMuted, size: 18),
                                onPressed: () => setState(() => _items.remove(it)),
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 16),
                      // Summary box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.surfaceCardBorder),
                        ),
                        child: Column(
                          children: [
                            _buildSumRow('Subtotal', '₹ ${_subtotal.toStringAsFixed(0)}'),
                            const SizedBox(height: 6),
                            _buildSumRow('GST / Tax (18%)', '₹ ${_taxTotal.toStringAsFixed(0)}'),
                            const Divider(color: AppColors.surfaceCardBorder, height: 18),
                            _buildSumRow('Grand Total Quote', '₹ ${_grandTotal.toStringAsFixed(0)}', isBold: true),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Text('Estimated Duration', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _durationController,
                        style: const TextStyle(color: AppColors.whitePrimary, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'e.g. 3–4 Hours or Same day',
                          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                          filled: true,
                          fillColor: AppColors.surfaceElevated,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Text('Notes to Customer', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _notesController,
                        maxLines: 2,
                        style: const TextStyle(color: AppColors.whitePrimary, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Additional remarks...',
                          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                          filled: true,
                          fillColor: AppColors.surfaceElevated,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // 3. SEND BUTTON
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  border: const Border(top: BorderSide(color: AppColors.surfaceElevatedBorder)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whitePrimary,
                      foregroundColor: AppColors.textDark,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _isSending ? null : _sendQuoteToCustomer,
                    child: _isSending
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.textDark, strokeWidth: 2))
                        : Text('Send Quote of ₹ ${_grandTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSumRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isBold ? AppColors.whitePrimary : AppColors.textSecondary,
            fontSize: isBold ? 14 : 12,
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

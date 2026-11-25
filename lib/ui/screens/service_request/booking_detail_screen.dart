import 'package:flutter/material.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import 'garage_quote_editor_screen.dart';
import 'quote_review_screen.dart';

class BookingDetailScreen extends StatefulWidget {
  final Booking? booking;
  final String? bookingId;

  const BookingDetailScreen({
    super.key,
    this.booking,
    this.bookingId,
  }) : assert(booking != null || bookingId != null, 'Either booking or bookingId must be provided');

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  Booking? _rawBooking;
  Booking get _booking => _rawBooking!;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rawBooking = widget.booking;
    _refreshBooking();
  }

  Future<void> _refreshBooking() async {
    final id = _rawBooking?.id ?? widget.bookingId;
    if (id == null) return;
    setState(() => _isLoading = true);
    try {
      final updated = await AuthService.instance.bookingRepo.getBookingDetails(id);
      if (updated != null && mounted) {
        setState(() => _rawBooking = updated);
      }
    } catch (e) {
      debugPrint('Refresh booking notice: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_rawBooking == null) {
      return Scaffold(
        backgroundColor: AppColors.canvasDark,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.whitePrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Booking Details',
            style: TextStyle(
              color: AppColors.whitePrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.whitePrimary),
        ),
      );
    }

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
                      'Service Request Status',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.whitePrimary),
                            )
                          : const Icon(Icons.refresh_rounded, color: AppColors.whitePrimary, size: 22),
                      onPressed: _isLoading ? null : _refreshBooking,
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
                      // Status Pill Header
                      _buildStatusCard(),

                      const SizedBox(height: 16),

                      // Quote Section
                      _buildQuoteSection(),

                      const SizedBox(height: 16),

                      // Vehicle & Garage Card
                      _buildVehicleAndGarageCard(),

                      const SizedBox(height: 16),

                      // Complaint & Preferred Time Card
                      _buildRequestDetailsCard(),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    final statusColor = _getStatusColor(_booking.status);
    final statusLabel = _getStatusLabel(_booking.status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.surfaceCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _booking.serviceName ?? 'General Service',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor, width: 1),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Requested on ${_booking.createdAt.day} ${_getMonthName(_booking.createdAt.month)} ${_booking.createdAt.year}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteSection() {
    final estimate = _booking.activeEstimate;

    if (_booking.quoteStatus == 'sent' && estimate != null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.statusGreen, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.request_quote_rounded, color: AppColors.statusGreen, size: 24),
                const SizedBox(width: 10),
                const Text(
                  'Quote Received!',
                  style: TextStyle(color: AppColors.whitePrimary, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '₹ ${estimate.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppColors.statusGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${_booking.garageName ?? 'The garage'} has reviewed your vehicle and sent an itemized quote.',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            if (estimate.estimatedDuration != null) ...[
              const SizedBox(height: 6),
              Text(
                'Est. Duration: ${estimate.estimatedDuration}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whitePrimary,
                  foregroundColor: AppColors.textDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuoteReviewScreen(booking: _booking, estimate: estimate),
                    ),
                  );
                  _refreshBooking();
                },
                child: const Text('Review & Approve Quote', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );
    } else if (_booking.quoteStatus == 'approved') {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.statusGreen, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.statusGreen, size: 22),
                SizedBox(width: 10),
                Text(
                  'Quote Approved — Booking Confirmed',
                  style: TextStyle(color: AppColors.statusGreen, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'You approved this service for ₹${estimate?.total.toStringAsFixed(0) ?? '0'}. The garage is expecting your vehicle on ${_booking.preferredDate.day} ${_getMonthName(_booking.preferredDate.month)} at ${_booking.preferredTime}.',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.3),
            ),
          ],
        ),
      );
    } else if (_booking.quoteStatus == 'rejected') {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.statusRedBadgeBg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.cancel_rounded, color: Colors.redAccent, size: 22),
                SizedBox(width: 10),
                Text(
                  'Quote Declined',
                  style: TextStyle(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            if (_booking.rejectionReason != null) ...[
              const SizedBox(height: 8),
              Text(
                'Reason: ${_booking.rejectionReason}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ],
        ),
      );
    } else {
      // Pending state
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.surfaceElevatedBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.hourglass_top_rounded, color: AppColors.statusCyan, size: 22),
                SizedBox(width: 10),
                Text(
                  'Waiting for Quote',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_booking.garageName ?? 'The garage'} will review your vehicle and send an itemized quote. You will receive a notification as soon as the quote is ready.',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.3),
            ),
            const SizedBox(height: 16),

            // Demo Garage Quoting Simulator Button for Testing
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.statusCyan,
                side: const BorderSide(color: AppColors.statusCyan, width: 1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                minimumSize: const Size(double.infinity, 44),
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GarageQuoteEditorScreen(booking: _booking),
                  ),
                );
                _refreshBooking();
              },
              icon: const Icon(Icons.handyman_outlined, size: 18),
              label: const Text('Simulate Demo Garage Quote', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildVehicleAndGarageCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.surfaceCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car_rounded, color: AppColors.whitePrimary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${_booking.vehicleName ?? 'Vehicle'} (${_booking.vehicleReg ?? 'Reg'})',
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.surfaceCardBorder, height: 24),
          Row(
            children: [
              const Icon(Icons.storefront_rounded, color: AppColors.whitePrimary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _booking.garageName ?? 'Drift Partner Garage',
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    if (_booking.garageArea != null)
                      Text(
                        _booking.garageArea!,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.surfaceCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointment & Problem Details',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, color: AppColors.textSecondary, size: 16),
              const SizedBox(width: 8),
              Text(
                '${_booking.preferredDate.day} ${_getMonthName(_booking.preferredDate.month)} ${_booking.preferredDate.year} at ${_booking.preferredTime}',
                style: const TextStyle(color: AppColors.whitePrimary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Customer Complaint:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            _booking.customerComplaint,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.4),
          ),
          if (_booking.notes != null && _booking.notes!.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Additional Notes:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              _booking.notes!,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'requested':
        return AppColors.statusCyan;
      case 'quoted':
        return AppColors.statusAmber;
      case 'confirmed':
        return AppColors.statusGreen;
      case 'rejected':
      case 'cancelled':
        return Colors.redAccent;
      case 'completed':
        return AppColors.whitePrimary;
      default:
        return AppColors.statusCyan;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'requested':
        return '● Requested';
      case 'quoted':
        return '● Quote Ready';
      case 'confirmed':
        return '● Confirmed';
      case 'rejected':
        return '● Rejected';
      case 'cancelled':
        return '● Cancelled';
      case 'checked_in':
        return '● In Service';
      case 'completed':
        return '● Completed';
      default:
        return '● Active';
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}

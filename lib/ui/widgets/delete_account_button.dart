import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/navigation/fade_route.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../screens/auth/sign_in_screen.dart';

/// Top-right Profile header action button that permanently deletes the user's
/// Drift cloud account, vehicle/service data, and local session cache.
class DeleteAccountButton extends StatelessWidget {
  final Future<void> Function()? onDeleteAccount;

  const DeleteAccountButton({
    super.key,
    this.onDeleteAccount,
  });

  static Future<void> confirmAndDelete(
    BuildContext context, {
    Future<void> Function()? onDeleteAccount,
  }) async {
    HapticFeedback.mediumImpact();
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => _DeleteAccountDialog(
        onDeleteAccount:
            onDeleteAccount ?? () => AuthService.instance.deleteAccount(),
      ),
    );

    if (deleted == true && context.mounted) {
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        FadePageRoute(
          duration: const Duration(milliseconds: 420),
          builder: (context) => const SignInScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Delete Account',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey<String>('delete_account_button'),
          onTap: () => confirmAndDelete(
            context,
            onDeleteAccount: onDeleteAccount,
          ),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.surfaceElevatedBorder,
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.iceSilver,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  final Future<void> Function() onDeleteAccount;

  const _DeleteAccountDialog({required this.onDeleteAccount});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _isDeleting = false;
  String? _errorMessage;

  Future<void> _handleConfirmDelete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await widget.onDeleteAccount();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDeleting,
      child: AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Delete Account?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This permanently deletes your account login, vehicles, checkups, repair records, and renewals from our database. Next time you sign in, you will need to set up a new account.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.surfaceElevatedBorder,
                  ),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.whitePrimary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed:
                _isDeleting ? null : () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surfaceElevated,
              foregroundColor: AppColors.whitePrimary,
              disabledBackgroundColor:
                  AppColors.surfaceElevated.withValues(alpha: 0.6),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(
                  color: AppColors.surfaceElevatedBorder,
                  width: 1,
                ),
              ),
            ),
            onPressed: _isDeleting ? null : _handleConfirmDelete,
            child: _isDeleting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.whitePrimary,
                    ),
                  )
                : const Text(
                    'Delete Account',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ],
      ),
    );
  }
}

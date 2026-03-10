import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
// ── Primary Button ────────────────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(text, style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Inter',
                  )),
                ],
              ),
      ),
    );
  }
}

// ── KosSmart App Bar ──────────────────────────────────────────────────────────
class KosSmartAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final List<Widget>? actions;
  final Widget? leading;

  const KosSmartAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.actions,
    this.leading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: showBack,
      leading: leading ?? (showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            )
          : null),
      title: Text(title, style: const TextStyle(
        fontSize: 17, fontWeight: FontWeight.w700,
        color: AppColors.textPrimary, fontFamily: 'Inter',
      )),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }
}

// ── Status Badge ─────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config['bg'] as Color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        config['label'] as String,
        style: TextStyle(
          fontSize: 11, fontWeight: FontWeight.w600,
          color: config['text'] as Color, fontFamily: 'Inter',
        ),
      ),
    );
  }

  Map<String, dynamic> _getConfig(String s) {
    switch (s.toLowerCase()) {
      case 'active':
        return {'label': 'Aktif', 'bg': AppColors.successSurface, 'text': AppColors.success};
      case 'pending':
        return {'label': 'Menunggu', 'bg': AppColors.warningSurface, 'text': AppColors.primaryDark};
      case 'paid':
        return {'label': 'Lunas', 'bg': AppColors.successSurface, 'text': AppColors.success};
      case 'unpaid':
        return {'label': 'Belum Bayar', 'bg': AppColors.errorSurface, 'text': AppColors.error};
      case 'overdue':
        return {'label': 'Jatuh Tempo', 'bg': AppColors.errorSurface, 'text': AppColors.error};
      case 'cancelled':
        return {'label': 'Dibatalkan', 'bg': const Color(0xFFF1F5F9), 'text': AppColors.textSecondary};
      case 'completed':
        return {'label': 'Selesai', 'bg': AppColors.infoSurface, 'text': AppColors.info};
      case 'available':
        return {'label': 'Tersedia', 'bg': AppColors.successSurface, 'text': AppColors.success};
      case 'occupied':
        return {'label': 'Terisi', 'bg': AppColors.errorSurface, 'text': AppColors.error};
      default:
        return {'label': s, 'bg': const Color(0xFFF1F5F9), 'text': AppColors.textSecondary};
    }
  }
}

// ── Info Card ─────────────────────────────────────────────────────────────────
class InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? iconColor;

  const InfoCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: (iconColor ?? AppColors.primary).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary,
                fontWeight: FontWeight.w500, fontFamily: 'Inter',
              )),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary, fontFamily: 'Inter',
              )),
            ],
          )),
        ],
      ),
    );
  }
}

// ── Alert Banner ─────────────────────────────────────────────────────────────
class AlertBanner extends StatelessWidget {
  final String message;
  final AlertType type;

  const AlertBanner({super.key, required this.message, this.type = AlertType.error});

  @override
  Widget build(BuildContext context) {
    Color bg, border, textColor, iconColor;
    IconData icon;

    switch (type) {
      case AlertType.success:
        bg = AppColors.successSurface;
        border = AppColors.successBorder;
        textColor = AppColors.success;
        iconColor = AppColors.success;
        icon = Icons.check_circle_outline;
        break;
      case AlertType.warning:
        bg = AppColors.warningSurface;
        border = AppColors.primary;
        textColor = AppColors.primaryDark;
        iconColor = AppColors.primary;
        icon = Icons.warning_amber_outlined;
        break;
      case AlertType.info:
        bg = AppColors.infoSurface;
        border = AppColors.info;
        textColor = AppColors.info;
        iconColor = AppColors.info;
        icon = Icons.info_outline;
        break;
      default:
        bg = AppColors.errorSurface;
        border = AppColors.errorBorder;
        textColor = AppColors.error;
        iconColor = AppColors.error;
        icon = Icons.error_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: TextStyle(
            fontSize: 13, color: textColor,
            fontWeight: FontWeight.w500, fontFamily: 'Inter',
          ))),
        ],
      ),
    );
  }
}

enum AlertType { success, error, warning, info }

// ── Section Header ────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key, required this.title, this.actionText, this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.w700,
          color: AppColors.textPrimary, fontFamily: 'Inter',
        )),
        if (actionText != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
            child: Text(actionText!, style: const TextStyle(
              fontSize: 13, color: AppColors.primary,
              fontWeight: FontWeight.w600, fontFamily: 'Inter',
            )),
          ),
      ],
    );
  }
}

// ── Loading Widget ────────────────────────────────────────────────────────────
class LoadingWidget extends StatelessWidget {
  final String? message;
  const LoadingWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!, style: const TextStyle(
              fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Inter',
            )),
          ],
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String? buttonText;
  final VoidCallback? onButton;

  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.buttonText,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 40, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary, fontFamily: 'Inter',
            )),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(
                fontSize: 13, color: AppColors.textSecondary, fontFamily: 'Inter',
              )),
            ],
            if (buttonText != null) ...[
              const SizedBox(height: 20),
              PrimaryButton(text: buttonText!, onPressed: onButton, fullWidth: false),
            ],
          ],
        ),
      ),
    );
  }
}
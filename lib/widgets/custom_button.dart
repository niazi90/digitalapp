import 'package:flutter/material.dart';
import '../core/constants/constants.dart';

enum ButtonType { primary, secondary, success, warning, danger, outline }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonType type;
  final bool isLoading;
  final bool disabled;
  final IconData? icon;
  final bool fullWidth;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.isLoading = false,
    this.disabled = false,
    this.icon,
    this.fullWidth = false,
    this.height,
    this.padding,
    this.borderRadius = AppConstants.defaultBorderRadius,
  }) : super(key: key);

  Color _getBackgroundColor(BuildContext context) {
    switch (type) {
      case ButtonType.primary:
        return Theme.of(context).primaryColor;
      case ButtonType.secondary:
        return Theme.of(context).colorScheme.secondary;
      case ButtonType.success:
        return Color(AppConstants.successColorValue);
      case ButtonType.warning:
        return Color(AppConstants.warningColorValue);
      case ButtonType.danger:
        return Color(AppConstants.errorColorValue);
      case ButtonType.outline:
        return Colors.transparent;
    }
  }

  Color _getTextColor(BuildContext context) {
    if (type == ButtonType.outline) {
      return Theme.of(context).primaryColor;
    }
    return Colors.white;
  }

  Color _getBorderColor(BuildContext context) {
    if (type == ButtonType.outline) {
      return Theme.of(context).primaryColor;
    }
    return _getBackgroundColor(context);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height ?? 48,
      child: ElevatedButton(
        onPressed: disabled || isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _getBackgroundColor(context),
          foregroundColor: _getTextColor(context),
          disabledBackgroundColor: Colors.grey[300],
          disabledForegroundColor: Colors.grey[600],
          padding: padding ?? EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: BorderSide(
              color: _getBorderColor(context),
              width: type == ButtonType.outline ? 1.5 : 0,
            ),
          ),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null && !isLoading)
              Icon(icon, size: 20),
            if (icon != null && !isLoading)
              SizedBox(width: 8),
            if (isLoading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getTextColor(context),
                  ),
                ),
              )
            else
              Text(
                text,
                style: TextStyle(
                  fontSize: AppConstants.mediumText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (isLoading && icon == null)
              SizedBox(width: 8),
            if (isLoading && icon == null)
              const Text(
                'Loading...',
                style: TextStyle(
                  fontSize: AppConstants.mediumText,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class IconButtonCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final bool disabled;
  final String? tooltip;

  const IconButtonCircle({
    super.key,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size = 48,
    this.iconSize = 24,
    this.disabled = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // ignore: deprecated_member_use
        color: backgroundColor ?? Theme.of(context).primaryColor.withOpacity(0.1),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          size: iconSize,
          color: iconColor ?? Theme.of(context).primaryColor,
        ),
        onPressed: disabled ? null : onPressed,
        tooltip: tooltip,
        splashRadius: size / 2,
      ),
    );
  }
}
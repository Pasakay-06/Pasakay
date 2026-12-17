import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/theme/app_colors.dart';
import '../models/admin_models.dart';

String friendlyError(Object error) {
  final message = error.toString().toLowerCase();

  // Network / connection errors
  if (error is SocketException ||
      message.contains('failed to fetch') ||
      message.contains('connection refused') ||
      message.contains('host not found') ||
      message.contains('dns') ||
      message.contains('connection reset')) {
    return 'Unable to connect to the server. Please check your internet connection.';
  }

  // Auth errors from Supabase Auth
  if (error is AuthException) {
    if (message.contains('invalid_credentials') ||
        message.contains('invalid login') ||
        message.contains('wrong password')) {
      return 'Invalid email or password. Please try again.';
    }
    if (message.contains('email_not_confirmed') ||
        message.contains('email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (message.contains('too_many_requests') ||
        message.contains('too many')) {
      return 'Too many failed attempts. Please try again later.';
    }
    if (message.contains('user_not_found') ||
        message.contains('user not found')) {
      return 'No account found with this email address.';
    }
    return 'Authentication failed. Please try again.';
  }

  // Database errors from Supabase PostgREST
  if (error is PostgrestException) {
    final dbMsg = error.message.toLowerCase();
    if (dbMsg.contains('permission') || dbMsg.contains('unauthorized')) {
      return 'You do not have permission to do this.';
    }
    if (dbMsg.contains('not found')) {
      return 'The requested information could not be found.';
    }
    if (dbMsg.contains('duplicate') || dbMsg.contains('already exists')) {
      return 'This information already exists.';
    }
    return 'The database could not complete this request.';
  }

  // HTTP status codes
  if (message.contains('401') || message.contains('unauthorized')) {
    return 'Your session has expired. Please sign in again.';
  }
  if (message.contains('403') || message.contains('forbidden')) {
    return 'You are not allowed to access this.';
  }
  if (message.contains('404') || message.contains('not found')) {
    return 'The page or information you are looking for could not be found.';
  }
  if (message.contains('500') ||
      message.contains('internal server error') ||
      message.contains('service unavailable')) {
    return 'The server is having trouble. Please try again later.';
  }

  // Fallback: simple, no technical jargon
  return 'Something went wrong. Please try again.';
}

void showError(BuildContext context, Object error) {
  final message = friendlyError(error);
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Error'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

void showInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(width: 16), action!],
      ],
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'active' || 'completed' => (AppColors.successSoft, AppColors.success),
      'pending_verification' ||
      'received' ||
      'in_progress' =>
        (AppColors.warningSoft, AppColors.warning),
      'suspended' || 'denied' => (AppColors.dangerSoft, AppColors.danger),
      'retained' => (AppColors.infoSoft, AppColors.info),
      _ => (AppColors.surfaceMuted, AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        statusLabel(status),
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search, size: 20),
          isDense: true,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      ),
    );
  }
}

class DataCard extends StatelessWidget {
  const DataCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    required this.onTap,
  });

  final String label;
  final String value;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              caption,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class TableHeader extends StatelessWidget {
  const TableHeader({super.key, required this.cells});

  final List<String> cells;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          for (final cell in cells)
            Expanded(
              flex: cell == cells.first ? 2 : 1,
              child: Text(
                cell,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String label,
  String? initial,
  String confirmLabel = 'Save',
  bool obscure = false,
  int maxLines = 1,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        obscureText: obscure,
        maxLines: maxLines,
        autofocus: true,
        decoration: InputDecoration(labelText: label),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

Future<void> copyText(BuildContext context, String value) async {
  await Clipboard.setData(ClipboardData(text: value));
  if (context.mounted) showInfo(context, 'Copied');
}

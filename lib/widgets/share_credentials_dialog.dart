import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../models/astrologer_model.dart';

class ShareCredentialsDialog extends StatefulWidget {
  final AstrologerModel astrologer;
  final String password;

  const ShareCredentialsDialog({
    super.key,
    required this.astrologer,
    required this.password,
  });

  static Future<void> show(BuildContext context, {
    required AstrologerModel astrologer,
    required String password,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ShareCredentialsDialog(
        astrologer: astrologer,
        password: password,
      ),
    );
  }

  @override
  State<ShareCredentialsDialog> createState() => _ShareCredentialsDialogState();
}

class _ShareCredentialsDialogState extends State<ShareCredentialsDialog> {
  bool _obscurePassword = false;

  String _generateMessage() {
    return '''🌟 Welcome to OmAstro, ${widget.astrologer.displayName}!

Your Astrologer account has been created by the Admin. Please log into the OmAstro mobile app to complete your profile, specialization, and consultation rates:

📱 Login Credentials:
• Email: ${widget.astrologer.email}
• Password: ${widget.password}
• Mode: Toggle "I'm an Astrologer" on the sign-in screen

🚀 Steps to Get Started:
1. Open the OmAstro Mobile App
2. On the Sign In screen, switch the toggle to "I'm an Astrologer"
3. Enter your email and password above
4. Complete your onboarding form (bio, rates, skills)
5. Start receiving chat, audio, and video consultations!

Need help? Contact the OmAstro Operations Team.''';
  }

  Future<void> _copyToClipboard() async {
    final message = _generateMessage();
    await Clipboard.setData(ClipboardData(text: message));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.statusActive, size: 20),
            SizedBox(width: 8),
            Text('Credentials copied to clipboard!'),
          ],
        ),
        backgroundColor: AppTheme.bgElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _shareOnWhatsApp() async {
    final message = _generateMessage();
    final url = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await _copyToClipboard();
      }
    } catch (e) {
      if (mounted) {
        await _copyToClipboard();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderGold, width: 1.2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.goldGlow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderGold),
                    ),
                    child: const Icon(
                      Icons.share_outlined,
                      color: AppTheme.primaryGold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Astrologer Credentials',
                          style: TextStyle(
                            color: AppTheme.textWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Share these login details with ${widget.astrologer.displayName}',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppTheme.textDim, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Credentials Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  children: [
                    // Email row
                    Row(
                      children: [
                        const Icon(Icons.mail_outline, size: 16, color: AppTheme.textDim),
                        const SizedBox(width: 10),
                        const Text(
                          'Email:',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SelectableText(
                            widget.astrologer.email,
                            style: const TextStyle(
                              color: AppTheme.textWhite,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: AppTheme.borderSubtle, height: 20),
                    // Password row
                    Row(
                      children: [
                        const Icon(Icons.lock_outline, size: 16, color: AppTheme.textDim),
                        const SizedBox(width: 10),
                        const Text(
                          'Password:',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SelectableText(
                            _obscurePassword ? '••••••••••••' : widget.password,
                            style: const TextStyle(
                              color: AppTheme.primaryGold,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        IconButton(
                          iconSize: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: AppTheme.textDim,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Step notice
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.statusPendingBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.statusPending.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.statusPending, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Zero-State Flow: On first login in the mobile app, the astrologer will be prompted to fill their bio, photo, and per-minute rates.',
                        style: TextStyle(
                          color: AppTheme.statusPending,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copyToClipboard,
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Copy Message'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _shareOnWhatsApp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.send_rounded, size: 16),
                      label: const Text('Share to WhatsApp'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

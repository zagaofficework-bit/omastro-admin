import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/astrologer_model.dart';
import 'share_credentials_dialog.dart';

class AstrologerDetailsDialog extends StatelessWidget {
  final AstrologerModel astrologer;
  final VoidCallback onRefresh;

  const AstrologerDetailsDialog({
    super.key,
    required this.astrologer,
    required this.onRefresh,
  });

  static Future<void> show(BuildContext context, {
    required AstrologerModel astrologer,
    required VoidCallback onRefresh,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => AstrologerDetailsDialog(
        astrologer: astrologer,
        onRefresh: onRefresh,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPending = astrologer.isPendingOnboarding;

    return Dialog(
      backgroundColor: AppTheme.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderSubtle, width: 1.2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.bgElevated,
                    backgroundImage: astrologer.avatarUrl != null
                        ? NetworkImage(astrologer.avatarUrl!)
                        : null,
                    onBackgroundImageError: astrologer.avatarUrl != null
                        ? (_, _) {}
                        : null,
                    child: astrologer.avatarUrl == null
                        ? Text(
                            astrologer.initials,
                            style: const TextStyle(
                              color: AppTheme.primaryGold,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          astrologer.displayName,
                          style: const TextStyle(
                            color: AppTheme.textWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          astrologer.email,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isPending ? AppTheme.statusPendingBg : AppTheme.statusActiveBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isPending ? AppTheme.statusPending : AppTheme.statusActive,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            isPending ? 'Pending In-App Onboarding' : 'Verified & Active',
                            style: TextStyle(
                              color: isPending ? AppTheme.statusPending : AppTheme.statusActive,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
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
              const SizedBox(height: 24),

              // Rates Row
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _rateItem('Chat Rate', '₹${astrologer.chatRate.toStringAsFixed(0)}/min'),
                    _rateItem('Audio Call', '₹${astrologer.callRate.toStringAsFixed(0)}/min'),
                    _rateItem('Video Call', '₹${astrologer.videoRate.toStringAsFixed(0)}/min'),
                    _rateItem('Experience', '${astrologer.experienceYears} yrs'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Bio
              const Text(
                'Biography & Overview',
                style: TextStyle(
                  color: AppTheme.textDim,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Text(
                  astrologer.bio.isNotEmpty
                      ? astrologer.bio
                      : 'No bio provided yet. The astrologer will enter this in the mobile app during onboarding.',
                  style: TextStyle(
                    color: astrologer.bio.isNotEmpty ? AppTheme.textWhite : AppTheme.textDim,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Skills & Languages
              if (astrologer.skills.isNotEmpty || astrologer.languages.isNotEmpty) ...[
                const Text(
                  'Specialization & Languages',
                  style: TextStyle(
                    color: AppTheme.textDim,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...astrologer.skills.map(
                      (s) => Chip(
                        label: Text(s, style: const TextStyle(fontSize: 11, color: AppTheme.primaryGold)),
                        backgroundColor: AppTheme.goldGlow,
                        side: const BorderSide(color: AppTheme.borderGold),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                    ),
                    ...astrologer.languages.map(
                      (l) => Chip(
                        label: Text(l, style: const TextStyle(fontSize: 11, color: AppTheme.textWhite)),
                        backgroundColor: AppTheme.bgElevated,
                        side: const BorderSide(color: AppTheme.borderSubtle),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // Technical IDs
              const Text(
                'Dual-Auth Architecture Identifiers',
                style: TextStyle(
                  color: AppTheme.textDim,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  children: [
                    _idRow('Supabase UUID', astrologer.id),
                    const Divider(color: AppTheme.borderSubtle, height: 16),
                    _idRow('Firebase UID', astrologer.firebaseUid),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        ShareCredentialsDialog.show(
                          context,
                          astrologer: astrologer,
                          password: astrologer.initialPassword ?? 'OmAstroPassword#123',
                        );
                      },
                      icon: const Icon(Icons.share_outlined, size: 16),
                      label: const Text('Share Credentials'),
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

  Widget _rateItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.textDim, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.primaryGold,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _idRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        const SizedBox(width: 8),
        Expanded(
          child: SelectableText(
            value.isNotEmpty ? value : 'N/A',
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppTheme.textWhite,
              fontSize: 11,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }
}

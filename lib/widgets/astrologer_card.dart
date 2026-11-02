import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/astrologer_model.dart';
import 'share_credentials_dialog.dart';
import 'astrologer_details_dialog.dart';

class AstrologerCard extends StatelessWidget {
  final AstrologerModel astrologer;
  final VoidCallback onRefresh;

  const AstrologerCard({
    super.key,
    required this.astrologer,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = astrologer.isPendingOnboarding;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPending ? AppTheme.borderGold : AppTheme.borderSubtle,
          width: isPending ? 1.2 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => AstrologerDetailsDialog.show(
            context,
            astrologer: astrologer,
            onRefresh: onRefresh,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Row: Avatar + Name + Status + More
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 26,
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
                                    fontSize: 16,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              color: astrologer.isOnline
                                  ? AppTheme.statusActive
                                  : AppTheme.textDim,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppTheme.bgCard, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            astrologer.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            astrologer.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isPending ? AppTheme.statusPendingBg : AppTheme.statusActiveBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isPending ? AppTheme.statusPending : AppTheme.statusActive,
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isPending ? Icons.pending_actions_rounded : Icons.check_circle_rounded,
                                  size: 12,
                                  color: isPending ? AppTheme.statusPending : AppTheme.statusActive,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isPending ? 'Pending Onboarding' : 'Active Astrologer',
                                  style: TextStyle(
                                    color: isPending ? AppTheme.statusPending : AppTheme.statusActive,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Metrics Row
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _metricCol('Rating', '★ ${astrologer.rating.toStringAsFixed(1)}', AppTheme.primaryGold),
                      Container(width: 1, height: 24, color: AppTheme.borderSubtle),
                      _metricCol('Experience', '${astrologer.experienceYears}y', AppTheme.textWhite),
                      Container(width: 1, height: 24, color: AppTheme.borderSubtle),
                      _metricCol('Consulted', '${astrologer.totalMinutesConsulted}m', AppTheme.textWhite),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Rates or Pending notice
                if (isPending)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.goldGlow.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderGold.withValues(alpha: 0.4)),
                    ),
                    child: const Text(
                      'Zero-State: Awaiting astrologer login on the OmAstro app to set rates and profile details.',
                      style: TextStyle(color: AppTheme.primaryGoldLight, fontSize: 11),
                    ),
                  )
                else
                  Row(
                    children: [
                      const Icon(Icons.currency_rupee, size: 14, color: AppTheme.primaryGold),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Chat: ₹${astrologer.chatRate.toStringAsFixed(0)}/m  •  Call: ₹${astrologer.callRate.toStringAsFixed(0)}/m  •  Video: ₹${astrologer.videoRate.toStringAsFixed(0)}/m',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),

                // Action Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => ShareCredentialsDialog.show(
                          context,
                          astrologer: astrologer,
                          password: astrologer.initialPassword ?? 'OmAstroPassword#123',
                        ),
                        icon: const Icon(Icons.share_outlined, size: 14),
                        label: const Text('Share Credentials', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.bgSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: IconButton(
                        iconSize: 18,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textDim, size: 14),
                        onPressed: () => AstrologerDetailsDialog.show(
                          context,
                          astrologer: astrologer,
                          onRefresh: onRefresh,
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
    );
  }

  Widget _metricCol(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textDim,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

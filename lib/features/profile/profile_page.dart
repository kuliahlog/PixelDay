import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/profile/member_card.dart';
import 'package:pixelday/features/profile/team_data.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    this.members = teamMembers,
    this.activeAccountEmail,
    required this.openAbout,
    required this.onLogout,
  });

  final List<TeamMember> members;
  final String? activeAccountEmail;
  final Future<void> Function() openAbout;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(PixelDaySpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: PixelDayBreakpoints.maxFormWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Profil Tim', style: textTheme.headlineMedium),
              if (activeAccountEmail != null &&
                  activeAccountEmail!.trim().isNotEmpty) ...[
                const SizedBox(height: PixelDaySpacing.xs),
                Text(
                  'Akun demo aktif: $activeAccountEmail',
                  style: textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: PixelDaySpacing.lg),
              for (var i = 0; i < members.length; i++) ...[
                MemberCard(member: members[i]),
                if (i < members.length - 1)
                  const SizedBox(height: PixelDaySpacing.md),
              ],
              const SizedBox(height: PixelDaySpacing.xl),
              Wrap(
                spacing: PixelDaySpacing.md,
                runSpacing: PixelDaySpacing.sm,
                children: [
                  PixelShadowBox(
                    child: OutlinedButton(
                      onPressed: () {
                        openAbout();
                      },
                      child: const Text('Tentang PixelDay'),
                    ),
                  ),
                  PixelShadowBox(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: PixelDayColors.error,
                        foregroundColor: PixelDayColors.onPrimary,
                      ),
                      onPressed: () {
                        onLogout();
                      },
                      child: const Text('Keluar'),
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

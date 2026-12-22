import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/profile/team_data.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(PixelDaySpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PixelDayColors.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: Image.asset(
                    member.photoAsset,
                    fit: BoxFit.cover,
                    semanticLabel: 'Foto profil ${member.name}',
                    errorBuilder: (_, _, _) => Container(
                      color: PixelDayColors.primarySoft,
                      alignment: Alignment.center,
                      child: Text(
                        member.initials,
                        style: textTheme.titleLarge?.copyWith(
                          color: PixelDayColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: PixelDaySpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name, style: textTheme.titleLarge),
                  const SizedBox(height: PixelDaySpacing.xs),
                  Text(
                    'NPM ${member.npm}',
                    style: textTheme.labelLarge?.copyWith(
                      color: PixelDayColors.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: PixelDaySpacing.sm),
                  Text(member.role, style: textTheme.bodyLarge),
                  const SizedBox(height: PixelDaySpacing.xs),
                  Text(member.program, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

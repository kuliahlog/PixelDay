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
            ClipRRect(
              borderRadius: BorderRadius.circular(PixelDayRadius.pixel * 2),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Image.asset(
                  member.photoAsset,
                  fit: BoxFit.cover,
                  semanticLabel: 'Foto profil ${member.name}',
                  errorBuilder: (_, _, _) => Container(
                    color: PixelDayColors.emptyCell,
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
            const SizedBox(width: PixelDaySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name, style: textTheme.titleLarge),
                  const SizedBox(height: PixelDaySpacing.xs),
                  Text('NPM ${member.npm}', style: textTheme.labelLarge),
                  const SizedBox(height: PixelDaySpacing.xs),
                  Text(member.role, style: textTheme.bodyLarge),
                  const SizedBox(height: PixelDaySpacing.xs),
                  Text(
                    member.program,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


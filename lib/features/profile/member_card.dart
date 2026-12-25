import 'package:material_ui/material_ui.dart';
import 'package:pixelday/app/pixel_widgets.dart';
import 'package:pixelday/app/theme.dart';
import 'package:pixelday/features/profile/team_data.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PixelCard(
      padding: const EdgeInsets.all(PixelDaySpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PixelDayRadius.pixelControl),
              border: Border.all(color: PixelDayColors.pixelBorder, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: PixelDayColors.pixelShadow,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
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
                Text(
                  member.name,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PixelDaySpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: PixelDayColors.primarySoft,
                    borderRadius: BorderRadius.circular(PixelDayRadius.pixel),
                    border: Border.all(
                      color: PixelDayColors.pixelBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    'NPM ${member.npm}',
                    style: const TextStyle(
                      fontFamily: PixelDayFonts.display,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: PixelDayColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: PixelDaySpacing.sm),
                Text(
                  member.role,
                  style: textTheme.bodyMedium?.copyWith(
                    color: PixelDayColors.textPrimary,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: PixelDaySpacing.xs),
                Text(
                  member.program,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

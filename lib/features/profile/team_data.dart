class TeamMember {
  const TeamMember({
    required this.name,
    required this.npm,
    required this.role,
    required this.photoAsset,
    this.program = 'D4 Teknik Informatika · ULBI',
  });

  final String name;
  final String npm;
  final String role;
  final String photoAsset;
  final String program;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}

/// Data anggota kelompok PixelDay (terpisah dari akun login demo).
/// Lengkapi nama resmi Radit dan ganti avatar sementara di `assets/team/`
/// dengan foto asli sebelum membangun APK release.
const List<TeamMember> teamMembers = <TeamMember>[
  TeamMember(
    name: 'Ridwan Hakim Ramadhan',
    npm: '714240050',
    role: 'Kerangka, Sesi, Kalender, Detail & Profil',
    photoAsset: 'assets/team/ridwan.png',
  ),
  TeamMember(
    name: 'Radit',
    npm: '714240041',
    role: 'Kontrak, Store, Editor, Statistik & Tentang',
    photoAsset: 'assets/team/radit.png',
  ),
];

List<String> get teamMemberNames =>
    teamMembers.map((member) => member.name).toList(growable: false);


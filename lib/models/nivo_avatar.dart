class NivoAvatar {
  const NivoAvatar({
    required this.id,
    required this.name,
    required this.assetPath,
  });

  final String id;
  final String name;
  final String assetPath;

  static const defaultAvatar = NivoAvatar(
    id: 'bear',
    name: 'Bear',
    assetPath: 'assets/characters/bear/bear menyapa.png',
  );

  static const all = [
    defaultAvatar,
    NivoAvatar(
      id: 'chick',
      name: 'Chick',
      assetPath: 'assets/characters/chick/ayam menyapa.png',
    ),
    NivoAvatar(
      id: 'frog',
      name: 'Frog',
      assetPath: 'assets/characters/frog/kodok menyapa.png',
    ),
  ];

  static NivoAvatar byId(String? id) =>
      all.firstWhere((avatar) => avatar.id == id, orElse: () => defaultAvatar);
}

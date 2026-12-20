import 'package:flutter/material.dart';

import '../models/nivo_avatar.dart';
import '../widgets/student_avatar_image.dart';

const _nivoInk = Color(0xFF182B49);
const _nivoBlue = Color(0xFF4169E1);

class NivoAvatarPickerScreen extends StatelessWidget {
  const NivoAvatarPickerScreen({super.key, required this.selectedAvatarId});

  final String selectedAvatarId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pilih Avatar NIVO',
          style: TextStyle(color: _nivoInk, fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFFF8FAFF),
        foregroundColor: _nivoInk,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 360;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: NivoAvatar.all.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: compact ? 0.82 : 1,
                ),
                itemBuilder: (context, index) {
                  final avatar = NivoAvatar.all[index];
                  final selected = avatar.id == selectedAvatarId;
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      key: Key('nivo-avatar-${avatar.id}'),
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.of(context).pop(avatar),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? _nivoBlue
                                : const Color(0xFFE2E8F2),
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            StudentAvatarImage(avatarId: avatar.id, size: 96),
                            const SizedBox(height: 10),
                            Text(
                              avatar.name,
                              style: const TextStyle(
                                color: _nivoInk,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (selected) ...[
                              const SizedBox(height: 4),
                              const Icon(
                                Icons.check_circle_rounded,
                                color: _nivoBlue,
                                size: 18,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class PersonAvatar extends StatelessWidget {
  final String name;

  const PersonAvatar({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
      child: Text(
        // Người Việt gọi nhau bằng chữ cuối: "Nguyễn Văn Nam" là N của Nam.
        name.trim().split(RegExp(r'\s+')).last.characters.first.toUpperCase(),
        style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
      ),
    );
  }
}

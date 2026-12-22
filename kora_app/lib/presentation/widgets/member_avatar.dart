import 'package:flutter/material.dart';
import '../../core/theme/kora_colors.dart';
import '../../domain/models/member_profile.dart';

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.memberId,
    this.size = 24,
    this.showBorder = false,
  });

  final String memberId;
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final colors = context.koraColors;
    final member = MemberProfile.fromId(memberId) ?? MemberProfile.johnRueda;
    final isJohn = member == MemberProfile.johnRueda;

    final bg = isJohn ? colors.johnAvatar : colors.lauraAvatar;
    final fg = isJohn ? colors.johnOnAvatar : colors.lauraOnAvatar;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 2,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        member.initials,
        style: TextStyle(
          color: fg,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          height: 1,
        ),
      ),
    );
  }
}

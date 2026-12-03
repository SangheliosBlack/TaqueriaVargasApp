import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RowHeader extends StatelessWidget {
  final String title;
  final TextStyle? style;
  final Color? color;
  final double? width;
  final Alignment alignment;
  final bool isSorted;
  final bool ascending;
  final VoidCallback? onTap;

  const RowHeader({
    super.key,
    this.style,
    this.width,
    this.alignment = Alignment.center,
    this.color = Colors.white,
    required this.title,
    this.isSorted = false,
    this.ascending = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: width != null ? 0 : 1,
      child: Container(
        constraints: width == null
            ? const BoxConstraints()
            : BoxConstraints(maxWidth: width!, minWidth: width!),
        margin: EdgeInsets.symmetric(horizontal: 1),
        color: color,
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: InkWell(
          onTap: onTap,
          child: Row(
            mainAxisAlignment: alignment == Alignment.centerLeft
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Flexible(
                  child: Text(title,
                      style: style ??
                          GoogleFonts.poppins(
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                      overflow: TextOverflow.ellipsis)),
              if (isSorted)
                Icon(
                  ascending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 14,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

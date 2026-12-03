import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeaderLabel extends StatelessWidget {
  final String title;
  final List<Widget>? actionButtons;
  final ValueChanged<String>? onSearch;

  const HeaderLabel(
      {super.key, required this.title, this.actionButtons, this.onSearch});

  @override
  Widget build(BuildContext context) {
    if (title.isEmpty) {
      return SizedBox();
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.black.withValues(alpha: .8),
                fontSize: 20,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          if (onSearch != null)
            SizedBox(
              width: 320,
              height: 40,
              child: TextField(
                onChanged: onSearch,
                style: GoogleFonts.poppins(
                  color: Colors.black87,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
                decoration: InputDecoration(
                  hintText: 'Buscar',
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: Colors.grey.withValues(alpha: .15),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: Colors.grey.withValues(alpha: .15),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),
            ),
          if (actionButtons != null)
            ...actionButtons!.map(
              (button) => Padding(
                padding: const EdgeInsets.only(left: 12),
                child: button,
              ),
            ),
        ],
      ),
    );
  }
}

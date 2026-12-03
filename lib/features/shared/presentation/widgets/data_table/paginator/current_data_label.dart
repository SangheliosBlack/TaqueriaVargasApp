import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taqueria_vargas/features/shared/presentation/providers/cool_data_table.dart/cool_data_table_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class CurerrentDataLabel extends ConsumerWidget {
  final int dataLenght;
  final int totalDocuments;
  final int totalPages;

  const CurerrentDataLabel(
      {super.key,
      required this.dataLenght,
      required this.totalDocuments,
      required this.totalPages});

  @override
  Widget build(BuildContext context, ref) {
    final coolDataState = ref.watch(coolDataTableProvider);
    final quantity =
        coolDataState.showQuantity > 0 ? coolDataState.showQuantity : 1;

    if (totalDocuments == 0) {
      return Container(
        margin: EdgeInsets.only(right: 15),
        child: Text(
          "0 resultados",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 12,
          ),
        ),
      );
    }

    int from = (coolDataState.currentPage - 1) * quantity;

    int to = ((coolDataState.currentPage - 1) * quantity) + quantity;

    if (coolDataState.currentPage >= totalPages) {
      final remainder = totalDocuments % quantity;
      to = ((coolDataState.currentPage - 1) * quantity) +
          (remainder == 0 ? quantity : remainder);
    }

    return Container(
      margin: EdgeInsets.only(right: 15),
      child: Text(
        "$from - $to ${totalDocuments == 0 ? "" : " de $totalDocuments"} resultados",
        style: GoogleFonts.poppins(color: Colors.black, fontSize: 12),
      ),
    );
  }
}

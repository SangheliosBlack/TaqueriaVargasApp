import 'package:flutter/material.dart';

class RowCellCreation extends StatelessWidget {
  final List<Widget> widgets;

  const RowCellCreation({
    super.key,
    required this.widgets,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: widgets,
    );
  }
}

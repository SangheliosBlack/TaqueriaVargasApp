import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:taqueria_vargas/core/config/themes/main_theme.dart';
import '../../application/tables_controller.dart';
import '../../domain/entities/table_entity.dart';

class TableManagementScreen extends ConsumerStatefulWidget {
  static const String path = '/point-of-sale/table-management';
  const TableManagementScreen({super.key});

  @override
  ConsumerState<TableManagementScreen> createState() =>
      _TableManagementScreenState();
}

class _TableManagementScreenState extends ConsumerState<TableManagementScreen> {
  final _canvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(tablesControllerProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tablesControllerProvider);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Text('Administrador de mesas',
                    style: GoogleFonts.poppins(
                        fontSize: 20, color: Colors.black87)),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => _showAddDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar mesa'),
                ),
              ],
            ),
          ),
          Divider(color: Colors.grey.withValues(alpha: .1)),
          if (state.error != null)
            MaterialBanner(
              content: Text(state.error!),
              leading: const Icon(Icons.error_outline, color: Colors.red),
              actions: [
                TextButton(
                    onPressed: () =>
                        ref.read(tablesControllerProvider.notifier).load(),
                    child: const Text('Reintentar')),
              ],
            ),
          Expanded(child: _buildCanvas(state)),
        ],
      ),
    );
  }

  Widget _buildCanvas(TablesState state) {
    if (state.loading && state.tables.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!state.loading && state.tables.isEmpty) {
      return Center(
        child: Text('No hay mesas configuradas. Agrega la primera mesa.',
            style: GoogleFonts.poppins(color: Colors.black54)),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasWidth = math.max(0, constraints.maxWidth - 40).toDouble();
        final canvasHeight = math.max(0, constraints.maxHeight - 40).toDouble();

        return InteractiveViewer(
          constrained: false,
          minScale: .5,
          maxScale: 2.5,
          boundaryMargin: const EdgeInsets.all(100),
          child: Container(
            key: _canvasKey,
            width: canvasWidth,
            height: canvasHeight,
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blueGrey.withValues(alpha: .12)),
            ),
            child: Stack(
              children: state.tables
                  .map((table) => _buildTable(table, canvasWidth, canvasHeight))
                  .toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTable(
      TableEntity table, double canvasWidth, double canvasHeight) {
    final tableWidth = table.shape == 'rectangle' ? 130.0 : 100.0;

    return Positioned(
      left: (table.x * canvasWidth).clamp(0, canvasWidth - tableWidth),
      top: (table.y * canvasHeight).clamp(0, canvasHeight - 100),
      child: Draggable<TableEntity>(
        data: table,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: _tableTile(table, dragging: true),
        childWhenDragging: Opacity(opacity: .35, child: _tableTile(table)),
        onDragEnd: (details) {
          final canvasContext = _canvasKey.currentContext;
          final renderBox = canvasContext?.findRenderObject() as RenderBox?;
          if (renderBox == null) return;

          final local = renderBox.globalToLocal(details.offset);
          final maxX =
              (renderBox.size.width - tableWidth).clamp(0, double.infinity);
          final maxY = (renderBox.size.height - 100).clamp(0, double.infinity);
          ref.read(tablesControllerProvider.notifier).move(
                table,
                ((local.dx - tableWidth / 2) / renderBox.size.width)
                    .clamp(0, maxX / renderBox.size.width),
                ((local.dy - 50) / renderBox.size.height)
                    .clamp(0, maxY / renderBox.size.height),
              );
        },
        child: GestureDetector(
          onTap: () => _showTableDetails(table),
          child: _tableTile(table),
        ),
      ),
    );
  }

  Widget _tableTile(TableEntity table, {bool dragging = false}) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: table.shape == 'rectangle' ? 130 : 100,
        height: 100,
        decoration: BoxDecoration(
          color: AppTheme.primary.withValues(alpha: dragging ? .75 : 1),
          borderRadius: BorderRadius.circular(table.shape == 'round' ? 50 : 14),
          boxShadow: [
            BoxShadow(
                color: AppTheme.primary.withValues(alpha: .2), blurRadius: 8)
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              table.name,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${table.capacity} personas',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
            const Icon(Icons.open_with, color: Colors.white54, size: 15),
          ],
        ),
      ),
    );
  }

  Future<void> _showTableDetails(TableEntity table) async {
    var selectedShape = table.shape;
    await _showBlurredDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.white,
          elevation: 3,
          shadowColor: Colors.black.withValues(alpha: .07),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 320,
              maxWidth: 470,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 24, 26, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: .1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.table_restaurant_rounded,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Detalle de mesa',
                              style: GoogleFonts.poppins(
                                color: Colors.black87,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              table.name,
                              style: GoogleFonts.poppins(
                                color: Colors.black45,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded),
                        color: Colors.black45,
                        tooltip: 'Cerrar',
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primary,
                          AppTheme.primary.withValues(alpha: .78),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        _tablePreview(table.shape),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                table.name,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${table.capacity} personas',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withValues(alpha: .8),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _statusBadge(_statusLabel(table.status)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Información',
                    style: GoogleFonts.poppins(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          Icons.people_alt_outlined,
                          'Capacidad',
                          '${table.capacity} personas',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _infoCard(
                          Icons.open_with_rounded,
                          'Ubicación',
                          '${(table.x * 100).round()}%, ${(table.y * 100).round()}%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Cambiar forma',
                    style: GoogleFonts.poppins(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 220,
                      child: DropdownButton2<String>(
                        value: selectedShape,
                        customButton: _shapeSelectorButton(selectedShape),
                        underline: const SizedBox.shrink(),
                        items: [
                          _shapeMenuItem(
                            value: 'round',
                            label: 'Redonda',
                            selected: selectedShape == 'round',
                          ),
                          _shapeMenuItem(
                            value: 'square',
                            label: 'Cuadrada',
                            selected: selectedShape == 'square',
                          ),
                          _shapeMenuItem(
                            value: 'rectangle',
                            label: 'Rectangular',
                            selected: selectedShape == 'rectangle',
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedShape = value);
                          }
                        },
                        buttonStyleData: const ButtonStyleData(
                          height: 48,
                          width: 220,
                          overlayColor: WidgetStatePropertyAll(
                            Colors.transparent,
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          height: 48,
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          overlayColor: WidgetStatePropertyAll(
                            Colors.transparent,
                          ),
                          selectedMenuItemBuilder: _selectedMenuItemBuilder,
                        ),
                        dropdownStyleData: DropdownStyleData(
                          width: 220,
                          maxHeight: 180,
                          offset: const Offset(0, -14),
                          elevation: 1,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: Text(
                          'Cerrar',
                          style: GoogleFonts.poppins(
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: selectedShape == table.shape
                            ? null
                            : () async {
                                final updated = await ref
                                    .read(tablesControllerProvider.notifier)
                                    .updateShape(table, selectedShape);
                                if (dialogContext.mounted && updated) {
                                  Navigator.pop(dialogContext);
                                }
                              },
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          'Guardar cambios',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  DropdownMenuItem<String> _shapeMenuItem({
    required String value,
    required String label,
    required bool selected,
  }) {
    return DropdownMenuItem(
      value: value,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: selected ? Colors.white : Colors.black87,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  static Widget _selectedMenuItemBuilder(BuildContext context, Widget child) {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.centerLeft,
      child: DefaultTextStyle(
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        child: child,
      ),
    );
  }

  Widget _shapeSelectorButton(String shape) {
    final labels = {
      'round': 'Redonda',
      'square': 'Cuadrada',
      'rectangle': 'Rectangular',
    };

    return Container(
      width: 220,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.blueGrey.withValues(alpha: .14),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.category_outlined, color: AppTheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              labels[shape] ?? shape,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.black87,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(Icons.arrow_drop_down, color: AppTheme.primary),
        ],
      ),
    );
  }

  Widget _tablePreview(String shape) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Container(
        width: shape == 'rectangle' ? 45 : 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(shape == 'round' ? 30 : 8),
        ),
        child: Icon(
          Icons.table_restaurant_rounded,
          color: AppTheme.primary,
          size: 20,
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xfff7f8fb),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.black45,
                    fontSize: 10,
                  ),
                ),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.black87,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    const labels = {
      'AVAILABLE': 'Disponible',
      'OCCUPIED': 'Ocupada',
      'RESERVED': 'Reservada',
      'CLEANING': 'Limpieza',
      'DISABLED': 'Deshabilitada',
    };
    return labels[status] ?? status;
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final result = await _showBlurredDialog<bool>(
      context: context,
      builder: (_) => const _AddTableDialog(),
    );
    if (result == true && mounted) setState(() {});
  }

  Future<T?> _showBlurredDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar diálogo',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  color: Colors.black.withValues(alpha: .11),
                ),
              ),
            ),
            SafeArea(
              child: Center(child: builder(dialogContext)),
            ),
          ],
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curvedAnimation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .98, end: 1).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }
}

class _AddTableDialog extends ConsumerStatefulWidget {
  const _AddTableDialog();

  @override
  ConsumerState<_AddTableDialog> createState() => _AddTableDialogState();
}

class _AddTableDialogState extends ConsumerState<_AddTableDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _capacityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _capacityController = TextEditingController(text: '4');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Agregar mesa',
        style: GoogleFonts.poppins(
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              style: GoogleFonts.poppins(color: Colors.black87),
              decoration: InputDecoration(
                labelText: 'Nombre o número',
                labelStyle: GoogleFonts.poppins(color: Colors.black54),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa un nombre'
                  : null,
            ),
            TextFormField(
              controller: _capacityController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.poppins(color: Colors.black87),
              decoration: InputDecoration(
                labelText: 'Personas',
                labelStyle: GoogleFonts.poppins(color: Colors.black54),
              ),
              validator: (value) => int.tryParse(value ?? '') == null
                  ? 'Ingresa un número válido'
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancelar',
            style: GoogleFonts.poppins(color: AppTheme.primary),
          ),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            'Guardar',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final added = await ref.read(tablesControllerProvider.notifier).add(
          name: _nameController.text.trim(),
          capacity: int.parse(_capacityController.text),
        );

    if (mounted && added) {
      Navigator.pop(context, true);
    }
  }
}

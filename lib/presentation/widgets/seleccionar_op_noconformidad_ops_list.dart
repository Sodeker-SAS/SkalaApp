import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';

// Fix: lista OPs + filtro local en archivo propio; el sheet solo orquesta remisión → OP.
class SeleccionarOpNoconformidadOpsList extends StatefulWidget {
  const SeleccionarOpNoconformidadOpsList({
    super.key,
    required this.future,
    required this.errorMessage,
    required this.onSelect,
    this.remisionDe,
  });

  final Future<List<DetallesRemisionDetalles>> future;
  final String? errorMessage;
  final ValueChanged<DetallesRemisionDetalles> onSelect;
  // Fix: tab de la obra → remisión de cada OP (null en el tab de la remisión).
  final String? Function(DetallesRemisionDetalles item)? remisionDe;

  @override
  State<SeleccionarOpNoconformidadOpsList> createState() =>
      _SeleccionarOpNoconformidadOpsListState();
}

class _SeleccionarOpNoconformidadOpsListState
    extends State<SeleccionarOpNoconformidadOpsList> {
  final TextEditingController _searchController = TextEditingController();
  List<DetallesRemisionDetalles> _allOps = const [];
  List<DetallesRemisionDetalles> _filteredOps = const [];
  bool _loaded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredOps = _allOps;
        return;
      }
      // Fix: filtro en memoria por OP/descripción/remisión; no vuelve a pedir detalles.
      _filteredOps = _allOps.where((item) => _matches(item, query)).toList();
    });
  }

  void _setOps(List<DetallesRemisionDetalles> ops) {
    _allOps = ops;
    _loaded = true;
    final query = _searchController.text.trim().toLowerCase();
    _filteredOps = query.isEmpty
        ? ops
        : ops.where((item) => _matches(item, query)).toList();
  }

  bool _matches(DetallesRemisionDetalles item, String query) =>
      item.op.toLowerCase().contains(query) ||
      item.descripcion.toLowerCase().contains(query) ||
      (widget.remisionDe?.call(item)?.contains(query) ?? false);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DetallesRemisionDetalles>>(
      future: widget.future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (!_loaded && snapshot.hasData) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() => _setOps(snapshot.data!));
          });
        }

        if (_loaded && _allOps.isEmpty) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Text(
              widget.errorMessage ?? 'No hay OPs disponibles.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 14 * context.fontScale,
              ),
            ),
          );
        }

        if (!_loaded) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final queryTrim = _searchController.text.trim();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: _applyFilter,
                decoration: busquedaInputDecoration(
                  context,
                  hintText: 'Buscar OP o descripción...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textGrey,
                    size: 22,
                  ),
                  suffixIcon: queryTrim.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _applyFilter('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: _filteredOps.isEmpty
                  ? Center(
                      child: Text(
                        'No se encontraron OPs',
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 14 * context.fontScale,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                      itemCount: _filteredOps.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final item = _filteredOps[index];
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.secondary.withValues(
                              alpha: 0.12,
                            ),
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: AppColors.secondary,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'OP ${item.op}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14 * context.fontScale,
                              color: AppColors.primary,
                            ),
                          ),
                          subtitle: Text(
                            [
                              item.descripcion,
                              if (widget.remisionDe?.call(item) case final r?)
                                'Remisión Nº $r',
                            ].join('\n'),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12 * context.fontScale,
                              color: AppColors.textGrey,
                            ),
                          ),
                          trailing: Icon(
                            Icons.chevron_right,
                            color: AppColors.textGrey,
                          ),
                          onTap: () => widget.onSelect(item),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

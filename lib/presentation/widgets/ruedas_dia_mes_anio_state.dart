import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: extraído de fecha_qx_picker (archivo ≤300 líneas + State con widget).
const int _kFirstYear = 2000;
const int _kLastYear = 2100;

DateTime _clampFechaQx(DateTime date) {
  final first = DateTime(_kFirstYear);
  final last = DateTime(_kLastYear, 12, 31);
  if (date.isBefore(first)) return first;
  if (date.isAfter(last)) return last;
  return date;
}

class RuedasDiaMesAnio extends StatefulWidget {
  const RuedasDiaMesAnio({
    super.key,
    required this.initialDate,
    required this.onDateChanged,
  });

  final DateTime initialDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  State<RuedasDiaMesAnio> createState() => RuedasDiaMesAnioState();
}

class RuedasDiaMesAnioState extends State<RuedasDiaMesAnio> {
  static const _debounceMs = 120;
  static const _itemExtent = 40.0;

  late FixedExtentScrollController _diaController;
  late FixedExtentScrollController _mesController;
  late FixedExtentScrollController _anioController;
  Timer? _debounce;

  // Fix: no leer selectedItem en build; los controllers aún no tienen posición adjunta.
  late int _selectedDia;
  late int _selectedMes;
  late int _selectedAnio;

  DateTime get fechaActual {
    final maxDias = DateUtils.getDaysInMonth(_selectedAnio, _selectedMes);
    return DateTime(
      _selectedAnio,
      _selectedMes,
      _selectedDia.clamp(1, maxDias),
    );
  }

  @override
  void initState() {
    super.initState();
    final fecha = _clampFechaQx(widget.initialDate);
    _selectedDia = fecha.day;
    _selectedMes = fecha.month;
    _selectedAnio = fecha.year;
    _diaController = FixedExtentScrollController(initialItem: fecha.day - 1);
    _mesController = FixedExtentScrollController(initialItem: fecha.month - 1);
    _anioController = FixedExtentScrollController(
      initialItem: fecha.year - _kFirstYear,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _diaController.dispose();
    _mesController.dispose();
    _anioController.dispose();
    super.dispose();
  }

  void _notificarCambio() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: _debounceMs), () {
      if (!mounted) return;
      widget.onDateChanged(fechaActual);
    });
  }

  void _onDiaChanged(int index) {
    setState(() => _selectedDia = index + 1);
    _notificarCambio();
  }

  void _onMesAnioChanged({required int mes, required int anio}) {
    setState(() {
      _selectedMes = mes;
      _selectedAnio = anio;
      final maxDias = DateUtils.getDaysInMonth(_selectedAnio, _selectedMes);
      if (_selectedDia > maxDias) {
        _selectedDia = maxDias;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_diaController.hasClients) return;
          _diaController.jumpToItem(_selectedDia - 1);
        });
      }
    });
    _notificarCambio();
  }

  Widget _rueda({
    required FixedExtentScrollController controller,
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    required double width,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return SizedBox(
      width: width,
      height: 200,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: _itemExtent,
        perspective: 0.003,
        diameterRatio: 1.15,
        magnification: 1.08,
        useMagnifier: true,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onSelectedItemChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: itemCount,
          builder: itemBuilder,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxDias = DateUtils.getDaysInMonth(_selectedAnio, _selectedMes);

    return SizedBox(
      height: 236,
      child: Column(
        children: [
          SizedBox(
            height: 36,
            child: Row(
              children: const [
                _EtiquetaRueda(label: 'Día', width: 76),
                _EtiquetaRueda(label: 'Mes', width: 76),
                Expanded(child: _EtiquetaRueda(label: 'Año', width: null)),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: _itemExtent,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.20),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _rueda(
                      controller: _diaController,
                      itemCount: maxDias,
                      width: 76,
                      onSelectedItemChanged: _onDiaChanged,
                      itemBuilder: (_, index) => Center(
                        child: Text(
                          (index + 1).toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    _rueda(
                      controller: _mesController,
                      itemCount: 12,
                      width: 76,
                      onSelectedItemChanged: (index) => _onMesAnioChanged(
                        mes: index + 1,
                        anio: _selectedAnio,
                      ),
                      itemBuilder: (_, index) => Center(
                        child: Text(
                          (index + 1).toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _rueda(
                        controller: _anioController,
                        itemCount: _kLastYear - _kFirstYear + 1,
                        width: double.infinity,
                        onSelectedItemChanged: (index) => _onMesAnioChanged(
                          mes: _selectedMes,
                          anio: _kFirstYear + index,
                        ),
                        itemBuilder: (_, index) => Center(
                          child: Text(
                            '${_kFirstYear + index}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaRueda extends StatelessWidget {
  const _EtiquetaRueda({required this.label, required this.width});

  final String label;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final child = Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Colors.black54,
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return child;
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:skala/presentation/theme/app_color.dart';

/// Abre el selector de Fecha Qx (calendario o ruedas). Devuelve la fecha elegida o null.
Future<DateTime?> showFechaQxPicker(
  BuildContext context, {
  DateTime? initialDate,
}) {
  final fecha = initialDate ?? DateTime.now();
  final clamped = _clampFechaQx(fecha);

  return showDialog<DateTime>(
    context: context,
    builder: (_) => _FechaQxPickerDialog(initialDate: clamped),
  );
}

DateTime _clampFechaQx(DateTime date) {
  final first = DateTime(_kFirstYear);
  final last = DateTime(_kLastYear, 12, 31);
  if (date.isBefore(first)) return first;
  if (date.isAfter(last)) return last;
  return date;
}

const int _kFirstYear = 2000;
const int _kLastYear = 2100;
const double _kCalendarioAlturaIdeal = 288;
const double _kCalendarioCabeceraOculta = 56;
final DateTime _kFirstDate = DateTime(_kFirstYear);
final DateTime _kLastDate = DateTime(_kLastYear, 12, 31);

enum _FechaQxVista { calendario, ruedas }

class _FechaQxPickerDialog extends StatefulWidget {
  const _FechaQxPickerDialog({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_FechaQxPickerDialog> createState() => _FechaQxPickerDialogState();
}

class _FechaQxPickerDialogState extends State<_FechaQxPickerDialog> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;
  _FechaQxVista _vista = _FechaQxVista.calendario;
  final GlobalKey<_RuedasDiaMesAnioState> _ruedasKey = GlobalKey();

  static final _headerFormat = DateFormat('EEE, d MMM y', 'es');

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  void _setSelectedDate(DateTime date) {
    final clamped = _clampFechaQx(date);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _selectedDate = clamped;
        _displayedMonth = DateTime(clamped.year, clamped.month);
      });
    });
  }

  void _previousMonth() {
    final prev = DateTime(_displayedMonth.year, _displayedMonth.month - 1);
    if (prev.isBefore(DateTime(_kFirstYear, 1))) return;
    setState(() => _displayedMonth = prev);
  }

  void _nextMonth() {
    final next = DateTime(_displayedMonth.year, _displayedMonth.month + 1);
    if (next.isAfter(DateTime(_kLastYear, 12))) return;
    setState(() => _displayedMonth = next);
  }

  DateTime _fechaParaAceptar() {
    if (_vista == _FechaQxVista.ruedas) {
      return _ruedasKey.currentState?.fechaActual ?? _selectedDate;
    }
    return _selectedDate;
  }

  @override
  Widget build(BuildContext context) {
    final mesAnio = DateFormat('MM / yyyy').format(_displayedMonth);
    final puedeRetroceder = _displayedMonth.isAfter(DateTime(_kFirstYear, 1));
    final puedeAvanzar = _displayedMonth.isBefore(DateTime(_kLastYear, 12));
    final media = MediaQuery.of(context);
    final isLandscape = media.orientation == Orientation.landscape;
    final maxDialogHeight = media.size.height * (isLandscape ? 0.92 : 0.85);

    return Dialog(
      backgroundColor: Colors.white,
      clipBehavior: Clip.antiAlias,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 24 : 16,
        vertical: isLandscape ? 12 : 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isLandscape ? 420 : 400,
          maxHeight: maxDialogHeight,
        ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const cabeceraAprox = 91.0;
          const barraMesAprox = 54.0;
          const accionesAprox = 56.0;
          const botonCalendarioAprox = 48.0;
          const ruedasAprox = 236.0;
          final chromeFijo = cabeceraAprox +
              accionesAprox +
              (_vista == _FechaQxVista.calendario
                  ? barraMesAprox
                  : botonCalendarioAprox);
          // Fix: CalendarDatePicker con altura fija; solo el viewport hace scroll si falta espacio.
          // Comprimir el grid aplastaba los números en landscape.
          final cuerpoIdeal = _vista == _FechaQxVista.calendario
              ? _kCalendarioAlturaIdeal
              : ruedasAprox;
          final alturaCuerpo = (constraints.maxHeight - chromeFijo)
              .clamp(0.0, cuerpoIdeal);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FechaQxCabecera(fecha: _selectedDate, formato: _headerFormat),
              if (_vista == _FechaQxVista.calendario) ...[
                _BarraNavegacionMes(
                  mesAnio: mesAnio,
                  puedeRetroceder: puedeRetroceder,
                  puedeAvanzar: puedeAvanzar,
                  onTapMesAnio: () =>
                      setState(() => _vista = _FechaQxVista.ruedas),
                  onPrevious: _previousMonth,
                  onNext: _nextMonth,
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: alturaCuerpo),
                  child: SingleChildScrollView(
                    child: _CalendarioFechaQx(
                      displayedMonth: _displayedMonth,
                      selectedDate: _selectedDate,
                      onDateChanged: _setSelectedDate,
                    ),
                  ),
                ),
              ] else ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _vista = _FechaQxVista.calendario),
                    icon: Icon(Icons.calendar_month, color: AppColors.primary),
                    label: Text(
                      'Ver calendario',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: alturaCuerpo),
                  child: SingleChildScrollView(
                    child: _RuedasDiaMesAnio(
                      key: _ruedasKey,
                      initialDate: _selectedDate,
                      onDateChanged: _setSelectedDate,
                    ),
                  ),
                ),
              ],
              _BarraAccionesFechaQx(
                onCancelar: () => Navigator.of(context).pop(),
                onAceptar: () => Navigator.of(context).pop(_fechaParaAceptar()),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}

class _FechaQxCabecera extends StatelessWidget {
  const _FechaQxCabecera({required this.fecha, required this.formato});

  final DateTime fecha;
  final DateFormat formato;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fecha Qx',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.colortextofondo.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formato.format(fecha),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.colortextofondo,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarraNavegacionMes extends StatelessWidget {
  const _BarraNavegacionMes({
    required this.mesAnio,
    required this.puedeRetroceder,
    required this.puedeAvanzar,
    required this.onTapMesAnio,
    required this.onPrevious,
    required this.onNext,
  });

  final String mesAnio;
  final bool puedeRetroceder;
  final bool puedeAvanzar;
  final VoidCallback onTapMesAnio;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTapMesAnio,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mesAnio,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      size: 30,
                      color: Colors.black87,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: puedeRetroceder ? onPrevious : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            onPressed: puedeAvanzar ? onNext : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _CalendarioFechaQx extends StatelessWidget {
  const _CalendarioFechaQx({
    required this.displayedMonth,
    required this.selectedDate,
    required this.onDateChanged,
  });

  final DateTime displayedMonth;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _kCalendarioAlturaIdeal,
      child: ClipRect(
        child: Transform.translate(
          offset: const Offset(0, -_kCalendarioCabeceraOculta),
          child: CalendarDatePicker(
            key: ValueKey('${displayedMonth.year}-${displayedMonth.month}'),
            initialDate: DateTime(
              displayedMonth.year,
              displayedMonth.month,
              selectedDate.day.clamp(
                1,
                DateUtils.getDaysInMonth(
                  displayedMonth.year,
                  displayedMonth.month,
                ),
              ),
            ),
            currentDate: DateTime.now(),
            firstDate: _kFirstDate,
            lastDate: _kLastDate,
            onDateChanged: onDateChanged,
            initialCalendarMode: DatePickerMode.day,
          ),
        ),
      ),
    );
  }
}

class _BarraAccionesFechaQx extends StatelessWidget {
  const _BarraAccionesFechaQx({
    required this.onCancelar,
    required this.onAceptar,
  });

  final VoidCallback onCancelar;
  final VoidCallback onAceptar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: onCancelar,
            child: Text('Cancelar', style: TextStyle(color: AppColors.primary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.colortextofondo,
            ),
            onPressed: onAceptar,
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }
}

class _RuedasDiaMesAnio extends StatefulWidget {
  const _RuedasDiaMesAnio({
    super.key,
    required this.initialDate,
    required this.onDateChanged,
  });

  final DateTime initialDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  State<_RuedasDiaMesAnio> createState() => _RuedasDiaMesAnioState();
}

class _RuedasDiaMesAnioState extends State<_RuedasDiaMesAnio> {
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

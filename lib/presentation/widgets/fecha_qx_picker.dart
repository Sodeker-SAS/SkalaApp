import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/barra_navegacion_mes_y_calendario.dart';
import 'package:skala/presentation/widgets/ruedas_dia_mes_anio_state.dart';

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
  final GlobalKey<RuedasDiaMesAnioState> _ruedasKey = GlobalKey();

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
            final chromeFijo =
                cabeceraAprox +
                accionesAprox +
                (_vista == _FechaQxVista.calendario
                    ? barraMesAprox
                    : botonCalendarioAprox);
            // Fix: CalendarDatePicker con altura fija; solo el viewport hace scroll si falta espacio.
            // Comprimir el grid aplastaba los números en landscape.
            final cuerpoIdeal = _vista == _FechaQxVista.calendario
                ? _kCalendarioAlturaIdeal
                : ruedasAprox;
            final alturaCuerpo = (constraints.maxHeight - chromeFijo).clamp(
              0.0,
              cuerpoIdeal,
            );

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _FechaQxCabecera(fecha: _selectedDate, formato: _headerFormat),
                if (_vista == _FechaQxVista.calendario) ...[
                  BarraNavegacionMes(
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
                      child: CalendarioFechaQx(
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
                      icon: Icon(
                        Icons.calendar_month,
                        color: AppColors.primary,
                      ),
                      label: Text(
                        'Ver calendario',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: alturaCuerpo),
                    child: SingleChildScrollView(
                      child: RuedasDiaMesAnio(
                        key: _ruedasKey,
                        initialDate: _selectedDate,
                        onDateChanged: _setSelectedDate,
                      ),
                    ),
                  ),
                ],
                BarraAccionesFechaQx(
                  onCancelar: () => Navigator.of(context).pop(),
                  onAceptar: () =>
                      Navigator.of(context).pop(_fechaParaAceptar()),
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

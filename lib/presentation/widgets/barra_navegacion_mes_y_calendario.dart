import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: constantes del calendario (antes _kFirstYear no estaba definido aquí).
const int _kFirstYear = 2000;
const int _kLastYear = 2100;
const double _kCalendarioAlturaIdeal = 288;
const double _kCalendarioCabeceraOculta = 56;
final DateTime _kFirstDate = DateTime(_kFirstYear);
final DateTime _kLastDate = DateTime(_kLastYear, 12, 31);

class BarraNavegacionMes extends StatelessWidget {
  const BarraNavegacionMes({
    super.key,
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

class CalendarioFechaQx extends StatelessWidget {
  const CalendarioFechaQx({
    super.key,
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

class BarraAccionesFechaQx extends StatelessWidget {
  const BarraAccionesFechaQx({
    super.key,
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

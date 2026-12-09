import 'package:flutter_test/flutter_test.dart';
import 'package:skala/domain/entities/user_role.dart';

void main() {
  test('reciben en obra el instalador y los roles de obra', () {
    for (final rol in [
      'instalador',
      'residente_obra',
      'supervisorObra',
      'coordinador_obra',
      'directorobra',
      ' Coordinador_Obra ',
    ]) {
      expect(UserRole.recibeEnObra(rol), isTrue, reason: rol);
    }
  });

  test('los demás roles no reciben', () {
    for (final rol in ['admin', 'conductor', 'asesor', '', null]) {
      expect(UserRole.recibeEnObra(rol), isFalse, reason: '$rol');
    }
  });
}

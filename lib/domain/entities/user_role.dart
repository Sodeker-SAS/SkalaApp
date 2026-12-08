enum UserRole {
  admin,
  installer,
  driver,
  unknown;

  // Fix: el rol viene tal cual lo envía el backend (español, sin normalizar).
  static UserRole fromRaw(String? raw) => switch (raw?.trim().toLowerCase()) {
    'admin' => UserRole.admin,
    'instalador' => UserRole.installer,
    'conductor' => UserRole.driver,
    _ => UserRole.unknown,
  };

  // Roles que reciben remisiones en obra: el instalador y el personal de obra.
  // Se comparan en minúscula porque el backend manda el nombre tal cual
  // (supervisorObra, directorobra).
  static const _rolesRecibenEnObra = {
    'instalador',
    'residente_obra',
    'supervisorobra',
    'coordinador_obra',
    'directorobra',
  };

  static bool recibeEnObra(String? raw) =>
      _rolesRecibenEnObra.contains(raw?.trim().toLowerCase());
}

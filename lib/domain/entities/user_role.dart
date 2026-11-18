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
}

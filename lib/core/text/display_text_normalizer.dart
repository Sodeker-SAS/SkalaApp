// Fix: convención de la app — textos de listas, API y DB se muestran en mayúsculas;
// un solo punto para mappers futuros sin repetir toUpperCase en cada pantalla.
String normalizeDisplayText(String value) => value.trim().toUpperCase();

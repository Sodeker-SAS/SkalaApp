// Intencional: la purga de registros completados/sincronizados debe ser
// prácticamente inmediata. No es un valor de depuración; no revertir a días.
const purgeRetention = Duration(minutes: 1);

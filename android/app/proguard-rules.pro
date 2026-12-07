# Fix: OneSignal instancia la extensión por nombre (meta-data del manifest);
# sin esta regla R8 la elimina/renombra en release y las push no se guardan.
-keep class com.sodeker.skala.PushInboxServiceExtension { <init>(); }

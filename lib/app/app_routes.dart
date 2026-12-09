import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/presentation/page/widget/scaner/scaner_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_route_args.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_scope.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_page.dart';
import 'package:skala/presentation/page/widget/lista_notificaciones/lista_notificaciones.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_obras_page.dart';
import 'package:skala/presentation/page/widget/lista_remision/lista_remision_page.dart';
import 'package:skala/presentation/page/widget/listado_estructura/listado_estructuras.dart'
    hide ListadoEstructuras;
import 'package:skala/presentation/page/widget/login/login_page.dart';
import 'package:skala/presentation/page/widget/menu/menu_scope.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidades_page.dart';
import 'package:skala/presentation/page/widget/recibir_etiqueta/recibir_etiqueta_page.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_noconformidad_page.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/sub_menu/sub_menu_page.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_obras_scope.dart';
import 'package:skala/presentation/utils/accion_escaneo.dart';

List<RouteBase> buildAppRoutes() => [
  GoRoute(path: '/login', builder: (_, _) => const LoginScope()),
  GoRoute(path: '/menu', builder: (_, _) => const MenuScope()),
  GoRoute(path: '/listado_obras', builder: (_, _) => const ListaObrasScope()),
  GoRoute(
    path: '/submennu_obra',
    builder: (context, state) {
      final obra = state.extra as Obra;
      return SubMenuScope(obra: obra);
    },
  ),
  GoRoute(
    path: '/listado_remision',
    builder: (context, state) {
      final obra = state.extra as Obra;
      return ListadoRemisionScope(obra: obra);
    },
  ),
  GoRoute(
    path: '/mis_remisiones',
    builder: (_, _) => ListadoRemisionScope(
      identificacionConductor: sesionActual()?.identificacion ?? '',
    ),
  ),
  GoRoute(
    path: '/scaner',
    builder: (context, state) {
      final soloCodigo = state.uri.queryParameters['modo'] == 'codigo';
      final extra = state.extra;
      final accion = extra is AccionEscaneo ? extra : null;
      return ScanerScope(
        soloDevolverCodigo: soloCodigo,
        accionPreseleccionada: accion,
      );
    },
  ),
  GoRoute(
    path: '/recibir_etiqueta',
    builder: (context, state) {
      final args = state.extra;
      if (args is! RecibirEtiquetaRouteArgs) {
        return const Scaffold(
          body: Center(child: Text('Etiqueta no encontrada')),
        );
      }
      return RecibirEtiquetaScope(etiqueta: args.etiqueta, piece: args.piece);
    },
  ),
  GoRoute(
    path: '/info_estructura',
    builder: (context, state) {
      // Instalador y personal de obra reciben; el resto solo consulta.
      final isInstaller = sesionActual()?.recibeEnObra ?? false;
      final extra = state.extra;
      final args = extra is DetalleRemisionRouteArgs
          ? extra
          : DetalleRemisionRouteArgs.fromRemision(extra as Remision);
      return InfoEstructuraScope(
        remision: args.remision,
        obra: args.obra,
        esInstalador: isInstaller,
      );
    },
  ),
  GoRoute(
    path: '/firma',
    builder: (context, state) {
      final args = state.extra;
      if (args is! FirmaRouteArgs) {
        throw StateError('Ruta /firma requiere FirmaRouteArgs en extra');
      }
      return FirmaScope(
        tipo: args.tipo,
        codigoRemision: args.codigoRemision,
        observacion: args.observacion,
      );
    },
  ),
  GoRoute(
    path: '/instalar',
    builder: (context, state) {
      final estructura = state.extra;
      if (estructura is! ListadoEstructuras) {
        return const Scaffold(
          body: Center(child: Text('Estructura no encontrada')),
        );
      }
      return InstalarScope(estructura: estructura);
    },
  ),
  GoRoute(
    path: UnidadesReferenciaRouteArgs.path,
    builder: (context, state) {
      final args = state.extra;
      if (args is! UnidadesReferenciaRouteArgs) {
        return const Scaffold(
          body: Center(child: Text('Referencia no encontrada')),
        );
      }
      return UnidadesReferenciaScope(args: args);
    },
  ),
  GoRoute(
    path: '/listado_estructura',
    builder: (context, state) {
      final obra = state.extra;
      if (obra is! Obra) {
        return const Scaffold(body: Center(child: Text('Obra no encontrada')));
      }
      return ListadoEstructurasScope(obra: obra);
    },
  ),
  GoRoute(
    path: '/seguimiento',
    builder: (context, state) {
      final obra = state.extra is Obra ? state.extra as Obra : null;
      return SeguimientoScope(consecutivoObra: obra?.referencia);
    },
  ),
  GoRoute(
    path: '/noconformidades',
    builder: (context, state) {
      final extra = state.extra;
      Obra? obra;
      String? codigoRemision;
      if (extra is Obra) {
        obra = extra;
      } else if (extra is Map) {
        final rawObra = extra['obra'];
        if (rawObra is Obra) obra = rawObra;
        final rawCodigo = extra['codigoRemision'];
        if (rawCodigo is String) codigoRemision = rawCodigo;
      }
      return NoconformidadesScope(obra: obra, codigoRemision: codigoRemision);
    },
  ),
  GoRoute(
    path: '/noconformidad_registro',
    builder: (context, state) {
      final borrador = state.extra;
      if (borrador is! Noconformidad) {
        return const Scaffold(
          body: Center(child: Text('No conformidad no encontrada')),
        );
      }
      return RegistrarNoconformidadPage(borrador: borrador);
    },
  ),
  GoRoute(
    path: '/tab_list_obras',
    builder: (context, state) {
      final obra = state.extra as Obra;
      // Fix: ?tab=instalar abre en Instalar (navegación reconstruida tras
      // escanear); sin parámetro sigue abriendo en Recibir.
      final initialIndex = state.uri.queryParameters['tab'] == 'instalar'
          ? 1
          : 0;
      // Fix: Recibir, Instalar, Seguimientos y No Conformidades.
      return DefaultTabController(
        length: 4,
        initialIndex: initialIndex,
        child: TabObrasScope(obra: obra),
      );
    },
  ),
  GoRoute(
    path: '/lista_notificaciones',
    builder: (_, _) => const ListaNotificaciones(),
  ),
];

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/presentation/controller/login_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

final _loginHeaderBlue = AppColors.primary;

/// Margen extra entre el card y el teclado (sube el valor = más espacio).
const _keyboardCardGap = 16;

/// Ancho máximo del card de login en pantallas anchas (móvil sigue a ancho completo menos padding).
const _loginCardMaxWidth = 400.0;

/// Qué tan abajo queda el card con teclado abierto (1.0 = pegado, 0.85 = más arriba).
const _keyboardAlignFactor = 0.8;

// Refactor: scope conserva el controller; la page solo UI y navegación (paso 6 Fase 2).
class LoginScope extends StatefulWidget {
  const LoginScope({super.key});

  @override
  State<LoginScope> createState() => _LoginScopeState();
}

class _LoginScopeState extends State<LoginScope> {
  late final LoginController _controller = createLoginController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Loginpage(controller: _controller);
  }
}

class Loginpage extends StatefulWidget {
  const Loginpage({super.key, required this.controller});

  final LoginController controller;

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {
  LoginController get _controller => widget.controller;

  // Fix: bypass intencional en desarrollo; cablear `_controller.iniciarSesion()`
  // cuando exista API real (controller/use case ya están listos).
  Future<void> _login() async {
    final ok = await _controller.iniciarSesion();
    if (!mounted) return;
    if (ok) {
      context.pushReplacement('/menu');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: AnnotatedRegion(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          resizeToAvoidBottomInset: false,
          // Fix: mismo layout en todos los tamaños; antes landscape/tablet usaban fila dividida.
          body: _buildPortraitLayout(),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout() {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final topInset = MediaQuery.paddingOf(context).top;
    final headerHeight = screenHeight * 0.40;

    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Colors.white)),
        // Fix: la referencia usa cabecera azul con curva en V sobre fondo blanco,
        // no un corte recto azul marino; ClipPath reproduce esa transición.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: headerHeight + topInset,
          child: ClipPath(
            clipper: const _LoginHeaderClipper(curveDepth: 32),
            child: ColoredBox(color: _loginHeaderBlue),
          ),
        ),
        Positioned(
          top: topInset,
          left: 0,
          right: 0,
          height: headerHeight * 0.45,
          child: Center(
            child: Image.asset(
              'assets/logo_blanco_skala_transparente.png',
              height: 72,
              fit: BoxFit.contain,
            ),
          ),
        ),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Fix: viewInsets + alineación continua pegan el card al teclado sin salto al cerrar.
              final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
              final keyboardT = (keyboardInset / 260).clamp(0.0, 1.0);
              final alignY = keyboardT * _keyboardAlignFactor;
              final visibleHeight = constraints.maxHeight - keyboardInset;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: keyboardInset + _keyboardCardGap,
                ),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: visibleHeight.clamp(
                        0.0,
                        constraints.maxHeight,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment(0, alignY),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        // Fix: tope de ancho en tablets/desktop; en móvil el padding ya lo acota.
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _loginCardMaxWidth,
                          ),
                          child: ListenableBuilder(
                            listenable: _controller,
                            builder: (context, _) {
                              return _LoginCard(
                                controller: _controller,
                                onlogin: _controller.busy ? null : _login,
                                onTogglePassword: _controller.toggleContrasena,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LoginCard extends StatelessWidget {
  _LoginCard({
    required this.controller,
    required this.onTogglePassword,
    required this.onlogin,
  });

  final LoginController controller;
  final VoidCallback onTogglePassword;
  final Future<void> Function()? onlogin;

  final _fieldBorder = AppColors.textGrey;
  final _labelColor = AppColors.textGrey;
  final _hintColor = AppColors.textGrey;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final hasError =
        controller.hasErrorUsuario || controller.hasErrorContrasena;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppBorderRadius.circular,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Iniciar sesión',
            style: TextStyle(
              fontSize: 22 * fontScale,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2D3340),
            ),
          ),
          const SizedBox(height: 28),
          _buildLabel('Usuario', fontScale),
          const SizedBox(height: 8),
          _buildField(
            controller: controller.usuarioController,
            hint: 'Ingresa tu usuario',
            hasError: controller.hasErrorUsuario,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 20),
          _buildLabel('Contraseña', fontScale),
          const SizedBox(height: 8),
          _buildField(
            controller: controller.contrasenaController,
            hint: 'Ingresa tu contraseña',
            hasError: controller.hasErrorContrasena,
            obscureText: controller.ocultarContrasena,
            textInputAction: TextInputAction.done,
            suffix: IconButton(
              onPressed: onTogglePassword,
              icon: Icon(
                controller.ocultarContrasena
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: _labelColor,
              ),
            ),
          ),
          if (hasError && controller.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              controller.errorMessage!,
              style: TextStyle(
                fontSize: 12 * fontScale,
                color: AppColors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 52 * fontScale,
            child: ElevatedButton(
              onPressed: onlogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: _loginHeaderBlue,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: _loginHeaderBlue.withValues(alpha: 0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: AppBorderRadius.circular,
                ),
              ),
              child: controller.busy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'INGRESAR',
                      style: TextStyle(
                        fontSize: 15 * fontScale,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, double fontScale) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13 * fontScale,
        color: _labelColor,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required bool hasError,
    bool obscureText = false,
    TextInputAction? textInputAction,
    Widget? suffix,
  }) {
    final errorColor = AppColors.danger;
    final focusColor = hasError ? errorColor : _loginHeaderBlue;

    return TextField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _hintColor, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        suffixIcon: suffix,
        border: OutlineInputBorder(
          borderRadius: AppBorderRadius.circular,
          borderSide: BorderSide(color: hasError ? errorColor : _fieldBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.circular,
          borderSide: BorderSide(color: hasError ? errorColor : _fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppBorderRadius.circular,
          borderSide: BorderSide(color: focusColor, width: 1.5),
        ),
      ),
    );
  }
}

class _LoginHeaderClipper extends CustomClipper<Path> {
  const _LoginHeaderClipper({required this.curveDepth});

  final double curveDepth;

  @override
  Path getClip(Size size) {
    // Fix: pico hacia abajo; antes la curva subía en el centro (^).
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - curveDepth)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height - curveDepth)
      ..close();
  }

  @override
  bool shouldReclip(covariant _LoginHeaderClipper oldClipper) =>
      oldClipper.curveDepth != curveDepth;
}

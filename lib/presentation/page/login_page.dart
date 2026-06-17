import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/controller/login_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';

final _loginHeaderBlue = AppColors.primary;

/// Margen extra entre el card y el teclado (sube el valor = más espacio).
const _keyboardCardGap = 16;

/// Qué tan abajo queda el card con teclado abierto (1.0 = pegado, 0.85 = más arriba).
const _keyboardAlignFactor = 0.8;

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {
  final _controller = LoginController();

  @override
  void dispose() {
    _controller.usuarioController.dispose();
    _controller.contrasenaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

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
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: false,
          body: isLandscape ? _buildLandscapeLayout() : _buildPortraitLayout(),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout() {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final topInset = MediaQuery.paddingOf(context).top;
    final headerHeight = screenHeight * 0.40;
    final maxW = screenWidth > 520 ? 400.0 : double.infinity;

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
              'assets/logo_blanco_skala.png',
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
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxW),
                          child: _LoginCard(
                            controller: _controller,
                            onTogglePassword: () =>
                                setState(_controller.toggleContrasena),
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

  Widget _buildLandscapeLayout() {
    return Row(
      children: [
        Expanded(
          child: ColoredBox(
            color: _loginHeaderBlue,
            child: SafeArea(
              right: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Image.asset(
                    'assets/logo_blanco_skala.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: Colors.white,
            child: SafeArea(
              left: false,
              child: Center(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _LoginCard(
                          controller: _controller,
                          onTogglePassword: () =>
                              setState(_controller.toggleContrasena),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.controller, required this.onTogglePassword});

  final LoginController controller;
  final VoidCallback onTogglePassword;

  static const _fieldBorder = Color(0xFFE0E4EC);
  static const _labelColor = Color(0xFF8A94A6);
  static const _hintColor = Color(0xFFB8BEC9);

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
        borderRadius: BorderRadius.circular(5),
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
          if (hasError) ...[
            const SizedBox(height: 12),
            Text(
              'Usuario o contraseña incorrecta',
              style: TextStyle(
                fontSize: 12 * fontScale,
                color: Colors.red.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 52 * fontScale,
            child: ElevatedButton(
              onPressed: () => context.push('/menu'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _loginHeaderBlue,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: _loginHeaderBlue.withValues(alpha: 0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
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
        hintStyle: const TextStyle(color: _hintColor, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        suffixIcon: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: hasError ? errorColor : _fieldBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: hasError ? errorColor : _fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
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

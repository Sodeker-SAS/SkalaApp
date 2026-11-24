import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/controller/login_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

final _loginHeaderBlue = AppColors.primary;

class LoginCard extends StatelessWidget {
  LoginCard({
    super.key,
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
              fontSize: AppFontSizes.title * fontScale,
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
                fontSize: AppFontSizes.caption * fontScale,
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
                        fontSize: AppFontSizes.subtitle * fontScale,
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
        fontSize: AppFontSizes.caption * fontScale,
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
        hintStyle: TextStyle(color: _hintColor, fontSize: AppFontSizes.body),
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

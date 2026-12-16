part of 'widgets.dart';

class AppTextFormField extends StatefulWidget {
  const AppTextFormField(
      {super.key,
      required this.labelText,
      required this.controller,
      this.isRequiredField = false,
      this.focusNode,
      this.labelIcon,
      this.obscureText = false,
      this.enableToggleObscure = false,
      this.enableToggleClearButton = true,
      this.validator,
      this.onChanged,
      this.autoValidateMode,
      this.textInputAction,
      this.keyboardType,
      this.enabled = true,
      this.errorStyle,
      this.maxLength,
      this.inputFormatters,
      this.onTap,
      this.suffixIcon,
      this.prefixIcon,
      this.prefixIconSize = 10,
      this.fillColor});

  final Widget? labelIcon;
  final String labelText;
  final bool isRequiredField;
  final FocusNode? focusNode;
  final bool obscureText;
  final bool enableToggleObscure;
  final bool enableToggleClearButton;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final AutovalidateMode? autoValidateMode;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final bool enabled;
  final TextStyle? errorStyle;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final Function()? onTap;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final double prefixIconSize;
  final Color? fillColor;

  @override
  State<AppTextFormField> createState() => AppTextFormFieldState();
}

class AppTextFormFieldState extends State<AppTextFormField> {
  late FocusNode focusNode;
  bool isObscureText = false;
  bool enableClear = false;
  bool showClearButton = false;

  @override
  void initState() {
    super.initState();
    isObscureText = widget.obscureText;
    _attachFocusNode();
    enableClear = widget.controller.text.isNotEmpty;
    widget.controller.addListener(handleClearAction);
  }

  void _attachFocusNode() {
    focusNode = widget.focusNode ?? FocusNode();
    showClearButton = focusNode.hasFocus;
    focusNode.addListener(handleClearVisibility);
  }

  void _detachFocusNode(AppTextFormField field) {
    focusNode.removeListener(handleClearVisibility);
    if (field.focusNode == null) focusNode.dispose();
  }

  @override
  void didUpdateWidget(covariant AppTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _detachFocusNode(oldWidget);
      _attachFocusNode();
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(handleClearAction);
      enableClear = widget.controller.text.isNotEmpty;
      widget.controller.addListener(handleClearAction);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(handleClearAction);
    _detachFocusNode(widget);
    super.dispose();
  }

  void handleToggleObscure() {
    if (!widget.enableToggleObscure) return;
    isObscureText = !isObscureText;
    setState(() {});
  }

  void handleClearAction() {
    final hasText = widget.controller.text.isNotEmpty;
    if (enableClear != hasText) setState(() => enableClear = hasText);
  }

  void handleClearVisibility() {
    showClearButton = focusNode.hasFocus;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var normalBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: SharedColors.neutral6,
        width: 0.9,
      ),
    );
    var errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: SharedColors.primaryRed,
        width: 0.9,
      ),
    );
    return Opacity(
      opacity: widget.enabled ? 1.0 : 0.5,
      child: TextFormField(
        controller: widget.controller,
        style: SharedTextTheme.medium16.copyWith(
          color: black1,
          height: 24 / 16,
        ),
        enabled: widget.enabled,
        validator: widget.validator,
        onChanged: widget.onChanged,
        autovalidateMode: widget.autoValidateMode,
        textInputAction: widget.textInputAction,
        keyboardType: widget.keyboardType,
        focusNode: focusNode,
        obscureText: isObscureText,
        maxLength: widget.maxLength,
        inputFormatters: widget.inputFormatters,
        onTap: widget.onTap,
        decoration: InputDecoration(
          counterText: '',
          border: normalBorder,
          filled: true,
          fillColor: widget.fillColor ?? white1,
          focusedBorder: normalBorder,
          enabledBorder: normalBorder,
          errorBorder: errorBorder,
          focusedErrorBorder: errorBorder,
          disabledBorder: normalBorder,
          suffixIconConstraints: const BoxConstraints(
            minWidth: 20,
            maxHeight: 20,
          ),
          suffixIcon: Padding(
            padding: EdgeInsets.only(right: 16.sp),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.suffixIcon != null) widget.suffixIcon!,
                if (widget.enableToggleObscure)
                  Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: GestureDetector(
                      onTap: handleToggleObscure,
                      behavior: HitTestBehavior.opaque,
                      child: Icon(
                        !isObscureText
                            ? Icons.remove_red_eye
                            : Icons.remove_red_eye_outlined,
                      ),
                    ),
                  ),
                if (widget.enableToggleClearButton && showClearButton)
                  Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: GestureDetector(
                      onTap: enableClear
                          ? () {
                              widget.controller.clear();
                              widget.onChanged?.call('');
                            }
                          : null,
                      behavior: HitTestBehavior.opaque,
                      child: Icon(
                        CupertinoIcons.clear_circled,
                        color: enableClear
                            ? SharedColors.grey
                            : SharedColors.lightGrey,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          errorStyle: widget.errorStyle ??
              SharedTextTheme.regular12.primaryRed.copyWith(
                height: 14 / 12,
              ),
          contentPadding: EdgeInsets.all(16.sp).copyWith(right: 0),
          isDense: true,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.labelIcon != null) ...[
                widget.labelIcon!,
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: widget.labelText,
                    children: [
                      if (widget.isRequiredField)
                        TextSpan(
                          text: ' *',
                          style: SharedTextTheme.regular16.primaryRed,
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SharedTextTheme.regular14.neutral4,
                ),
              ),
            ],
          ),
          prefixIcon: widget.prefixIcon != null
              ? SizedBox(
                  width: widget.prefixIconSize,
                  height: widget.prefixIconSize,
                  child: widget.prefixIcon,
                )
              : null,
        ),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/data/command/command_runner.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';
import 'package:test_agent_mobile/core/security/screen_security.dart';
import 'package:test_agent_mobile/shared/runs/data/models/runs/run_input_request_model.dart';

/// "Nomad needs your input": the agent's question, a field to answer it,
/// Send, and Skip (the agent carries on without the value).
class RunInputRequestCard extends ConsumerStatefulWidget {
  final String runId;
  final RunInputRequestModel request;

  /// Sends the answer ('' = skip). The card shows progress meanwhile.
  final Future<void> Function(String value) onSubmit;

  const RunInputRequestCard({
    super.key,
    required this.runId,
    required this.request,
    required this.onSubmit,
  });

  @override
  ConsumerState<RunInputRequestCard> createState() =>
      _RunInputRequestCardState();
}

class _RunInputRequestCardState extends ConsumerState<RunInputRequestCard> {
  final _controller = TextEditingController();
  late bool _obscure = widget.request.isSecret;

  @override
  void didUpdateWidget(RunInputRequestCard old) {
    super.didUpdateWidget(old);
    // A new question: start fresh.
    if (!widget.request.sameQuestionAs(old.request)) {
      _controller.clear();
      _obscure = widget.request.isSecret;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    widget.onSubmit(value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final request = widget.request;
    final busy = ref.watch(
      isCommandRunningProvider('run_input:${widget.runId}'),
    );
    final description = request.description?.trim() ?? '';

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: BorderSide(color: color, width: 1.5),
    );

    // Password questions: no screenshots / recordings while it's open.
    return SecureScreen(
      enabled: request.isSecret,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: c.warnDim,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: c.warn.withValues(alpha: 0.5), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.keyboard_alt_outlined, size: 18.sp, color: c.warn),
                SizedBox(width: 8.w),
                Text(
                  context.tr(LocaleKeys.runDetails_input_eyebrow),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: c.warn,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              request.prompt,
              style: TextStyle(
                fontFamily: 'Newsreader',
                fontSize: 19.sp,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: c.onSurface,
              ),
            ),
            if (description.isNotEmpty && description != request.prompt) ...[
              SizedBox(height: 4.h),
              Text(
                description,
                style: TextStyle(fontSize: 13.sp, color: c.textSecondary),
              ),
            ],
            SizedBox(height: 14.h),
            TextField(
              controller: _controller,
              autofocus: true,
              enabled: !busy,
              obscureText: _obscure,
              // Passwords and codes: no suggestions, and the keyboard must
              // not learn them.
              autocorrect: !request.isSensitive,
              enableSuggestions: !request.isSensitive,
              enableIMEPersonalizedLearning: !request.isSensitive,
              keyboardType: request.isOneTimeCode
                  ? TextInputType.number
                  : request.isEmail
                  ? TextInputType.emailAddress
                  : request.isSecret
                  ? TextInputType.visiblePassword
                  : TextInputType.text,
              autofillHints: request.isOneTimeCode
                  ? const [AutofillHints.oneTimeCode]
                  : request.isSecret
                  ? const [AutofillHints.password]
                  : null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              cursorColor: c.primary,
              style: TextStyle(fontSize: 15.sp, color: c.textPrimary),
              decoration: InputDecoration(
                hintText: request.isSecret
                    ? '••••••••'
                    : request.isOneTimeCode
                    ? context.tr(LocaleKeys.runDetails_input_codeHint)
                    : context.tr(LocaleKeys.runDetails_input_answerHint),
                hintStyle: TextStyle(fontSize: 15.sp, color: c.textMuted),
                filled: true,
                fillColor: c.surface,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 14.h,
                ),
                suffixIcon: request.isSecret
                    ? IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20.sp,
                          color: c.textMuted,
                        ),
                      )
                    : null,
                border: border(c.outlineVariant),
                enabledBorder: border(c.outlineVariant),
                focusedBorder: border(c.primary),
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                TextButton(
                  onPressed: busy ? null : () => widget.onSubmit(''),
                  child: Text(
                    context.tr(LocaleKeys.runDetails_input_skip),
                    style: TextStyle(fontSize: 13.sp, color: c.textSecondary),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 44.h,
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (context, value, _) => ElevatedButton.icon(
                      onPressed: busy || value.text.trim().isEmpty
                          ? null
                          : _send,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.primary,
                        foregroundColor: c.surface,
                        disabledBackgroundColor: c.outlineVariant,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                      ),
                      icon: busy
                          ? SizedBox(
                              width: 16.w,
                              height: 16.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: c.surface,
                              ),
                            )
                          : Icon(Icons.send_rounded, size: 16.sp),
                      label: Text(
                        context.tr(LocaleKeys.runDetails_input_send),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (request.isSecret) ...[
              SizedBox(height: 6.h),
              Text(
                context.tr(LocaleKeys.runDetails_input_secretNote),
                style: TextStyle(fontSize: 11.sp, color: c.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

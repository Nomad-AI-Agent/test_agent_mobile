import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:test_agent_mobile/core/network/errors/api_error_model.dart';
import 'package:test_agent_mobile/core/network/errors/local_status_codes.dart';

class ApiErrorFactory {
  ApiErrorFactory._();

  static ApiErrorModel get defaultError => ApiErrorModel(
    message: LocaleKeys.errors_messages_generic.tr(),
    type: ApiErrorType.defaultError,
    statusCode: LocalStatusCodes.defaultError,
  );

  static ApiErrorModel get parsingError => ApiErrorModel(
    message: LocaleKeys.errors_messages_parsing.tr(),
    type: ApiErrorType.parsingError,
    statusCode: LocalStatusCodes.unknown,
  );
}

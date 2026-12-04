import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vchat/core/constants/app_enums.dart';
import 'package:vchat/core/helpers/locale_helpers.dart';
import 'package:vchat/shared/presentation/cubits/locale/locale_states.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleState(Locale('en')));

  void setLocale(SupportedLocales supportedLocale) {
    emit(LocaleState(supportedLocale.locale));
  }
}

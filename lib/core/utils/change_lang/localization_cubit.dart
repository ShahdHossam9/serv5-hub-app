import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serv5_hub/core/utils/constants/storage_keys.dart';
import 'package:serv5_hub/core/utils/safe_cubit.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';

part 'localization_state.dart';

class LocalizationCubit extends Cubit<LocalizationState>
    with SafeEmitCubitMixin<LocalizationState> {
  LocalizationCubit(this._sharedPrefsHelper) : super(LocalizationInitial());
  final SharedPrefsHelper _sharedPrefsHelper;

  String get currentLangCode =>
      _sharedPrefsHelper.getString(StorageKeys.locale) ?? 'ar';

  String get appLanguageName =>
      currentLangCode == 'ar' ? '(AR) العربية' : '(EN) English';

  Future<void> changeLanguage(String langCode) async {
    if (isClosed) return;
    try {
      emit(LocalizationLoading());
      await _sharedPrefsHelper.setString(StorageKeys.locale, langCode);
      if (isClosed) return;
      emit(LocalizationSuccess(Locale(langCode)));
    } catch (e) {
      if (isClosed) return;
      emit(LocalizationFailure(e.toString()));
    }
  }

  Locale getLocale() {
    return Locale(currentLangCode);
  }

  bool isArabic() {
    return currentLangCode == 'ar';
  }
}

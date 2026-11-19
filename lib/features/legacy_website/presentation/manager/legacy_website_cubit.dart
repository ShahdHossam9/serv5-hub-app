import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'legacy_website_state.dart';

class LegacyWebsiteCubit extends Cubit<LegacyWebsiteState> {
  LegacyWebsiteCubit()
    : _controller = WebViewController(),
      super(const LegacyWebsiteState()) {
    _configureController();
  }

  static const String websiteUrl =
      'https://sup.serv5.net/admin/timesheets/timekeeping';

  final WebViewController _controller;

  WebViewController get controller => _controller;

  void _configureController() {
    _controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final Uri? uri = Uri.tryParse(request.url);
            final String scheme = uri?.scheme.toLowerCase() ?? '';
            if (scheme == 'http' || scheme == 'https') {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
          onPageStarted: (String url) {
            if (!isClosed) {
              emit(
                state.copyWith(
                  status: LegacyWebsiteStatus.loading,
                  progress: 0,
                  clearErrorMessage: true,
                ),
              );
            }
          },
          onProgress: (int progress) {
            if (!isClosed) {
              emit(state.copyWith(progress: progress));
            }
          },
          onPageFinished: (String url) => unawaited(_syncPageState()),
          onWebResourceError: (WebResourceError error) {
            if (!isClosed && (error.isForMainFrame ?? false)) {
              _emitFailure(error.description);
            }
          },
        ),
      );
  }

  Future<void> load() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: LegacyWebsiteStatus.loading,
        progress: 0,
        canGoBack: false,
        clearErrorMessage: true,
      ),
    );
    try {
      await _controller.loadRequest(Uri.parse(websiteUrl));
    } on PlatformException catch (error) {
      _emitFailure(error.message ?? error.code);
    }
  }

  Future<bool> goBackIfPossible() async {
    if (isClosed) return false;
    try {
      if (!await _controller.canGoBack()) return false;
      await _controller.goBack();
      if (!isClosed) {
        emit(state.copyWith(canGoBack: await _controller.canGoBack()));
      }
      return true;
    } on PlatformException catch (error) {
      _emitFailure(error.message ?? error.code);
      return false;
    }
  }

  Future<void> _syncPageState() async {
    if (isClosed) return;
    try {
      final bool canGoBack = await _controller.canGoBack();
      if (!isClosed) {
        emit(
          state.copyWith(
            status: LegacyWebsiteStatus.loaded,
            progress: 100,
            canGoBack: canGoBack,
            clearErrorMessage: true,
          ),
        );
      }
    } on PlatformException catch (error) {
      _emitFailure(error.message ?? error.code);
    }
  }

  void _emitFailure(String message) {
    if (!isClosed) {
      emit(
        state.copyWith(
          status: LegacyWebsiteStatus.failure,
          progress: 100,
          errorMessage: message,
        ),
      );
    }
  }
}

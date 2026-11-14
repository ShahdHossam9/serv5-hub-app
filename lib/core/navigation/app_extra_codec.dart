import 'dart:convert';

/// A [Codec] implementation for [GoRouter] that safely serializes supported
/// primitive navigation `extra` values for browser history and state restoration.
class AppExtraCodec extends Codec<Object?, Object?> {
  const AppExtraCodec();

  @override
  Converter<Object?, Object?> get decoder => const _AppExtraDecoder();

  @override
  Converter<Object?, Object?> get encoder => const _AppExtraEncoder();
}

class _AppExtraEncoder extends Converter<Object?, Object?> {
  const _AppExtraEncoder();

  @override
  Object? convert(Object? input) {
    return _encode(input);
  }

  static Object? _encode(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is num || value is bool || value is String) {
      return value;
    }
    return null;
  }
}

class _AppExtraDecoder extends Converter<Object?, Object?> {
  const _AppExtraDecoder();

  @override
  Object? convert(Object? input) {
    return _decode(input);
  }

  static Object? _decode(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is List) {
      return value.map(_decode).toList();
    }
    return value;
  }
}

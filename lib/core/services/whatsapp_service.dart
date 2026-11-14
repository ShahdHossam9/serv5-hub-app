/// WhatsApp integration boundary for the prototype.
///
/// The platform launcher is intentionally not enabled until the corresponding
/// native dependency is added to the application.
abstract class WhatsAppService {
  WhatsAppService._();

  static Future<bool> makeCall({required String phoneNumber}) async => false;

  static Future<bool> openPropertyInquiry({
    required String phoneNumber,
    required String propertyTitle,
    double? propertyPrice,
    required String propertyLocation,
    int? roomsCount,
    int? bathsCount,
    int? floorsCount,
    int? apartmentsCount,
  }) async => false;

  static Future<bool> openChat({
    required String phoneNumber,
    String message = '',
  }) async => false;
}

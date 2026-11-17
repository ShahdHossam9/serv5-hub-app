import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/features/attendance/data/models/check_in_request_model.dart';

void main() {
  test('serializes current location and optional Wi-Fi values', () {
    const CheckInRequestModel request = CheckInRequestModel(
      deviceId: 'device-id',
      latitude: 30.04442,
      longitude: 31.235712,
      wifiSsid: null,
      wifiBssid: null,
    );

    expect(request.toJson(), <String, dynamic>{
      'device_id': 'device-id',
      'latitude': 30.04442,
      'longitude': 31.235712,
      'wifi_ssid': null,
      'wifi_bssid': null,
    });
  });
}

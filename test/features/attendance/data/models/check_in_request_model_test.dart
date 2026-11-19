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

  test('serializes the documented check-out payload', () {
    const CheckInRequestModel request = CheckInRequestModel(
      deviceId: 'device-id',
      latitude: 30.04442,
      longitude: 31.235712,
      wifiSsid: 'Office',
      wifiBssid: '00:14:22:01:23:45',
    );

    expect(request.toCheckOutJson(), <String, dynamic>{
      'device_id': 'device-id',
      'latitude': 30.04442,
      'longitude': 31.235712,
    });
  });
}

import 'dart:convert';

import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Offline Wi-Fi network QR payload builder mapped to `wifi-qr-generator`.
///
/// Uses the ZXing `WIFI:` payload specification:
/// - `T:WPA;` covers WPA, WPA2, and WPA3-Personal PSK/SAE transition routers.
/// - `T:WEP;` supports legacy WEP routers with an explicit security warning.
/// - `T:nopass;` omits the password parameter for open networks.
class WifiQrExecutor implements ToolExecutor<WifiQrInput, QrPayloadOutput> {
  const WifiQrExecutor();

  static const String toolSlug = 'wifi-qr-generator';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;

  @override
  ToolValidationCode? validate(WifiQrInput input) {
    final ssid = input.ssid.trim();
    if (ssid.isEmpty || utf8.encode(ssid).length > 32) {
      return ToolValidationCode.invalidWifiSsid;
    }

    switch (input.security) {
      case WifiSecurityType.wpa:
        if (input.password.isEmpty) {
          return ToolValidationCode.missingWifiPassword;
        }
        if (input.password.length < 8 || input.password.length > 63) {
          return ToolValidationCode.weakWifiPassword;
        }
      case WifiSecurityType.wep:
        if (input.password.isEmpty) {
          return ToolValidationCode.missingWifiPassword;
        }
        if (input.password.length < 5 || input.password.length > 26) {
          return ToolValidationCode.weakWifiPassword;
        }
      case WifiSecurityType.open:
        break;
    }
    return null;
  }

  @override
  Future<ToolExecutionResult<QrPayloadOutput>> execute(
    WifiQrInput input,
  ) async {
    final sw = Stopwatch()..start();
    final validationError = validate(input);
    if (validationError != null) {
      return ToolExecutionFailure(code: validationError);
    }

    final ssid = _escapeWifiField(input.ssid.trim());
    final authType = switch (input.security) {
      WifiSecurityType.wpa => 'WPA',
      WifiSecurityType.wep => 'WEP',
      WifiSecurityType.open => 'nopass',
    };

    final buffer = StringBuffer('WIFI:T:$authType;S:$ssid;');
    if (input.security != WifiSecurityType.open) {
      buffer.write('P:${_escapeWifiField(input.password)};');
    }
    if (input.isHidden) {
      buffer.write('H:true;');
    }
    buffer.write(';');
    sw.stop();

    return ToolExecutionSuccess(
      output: QrPayloadOutput(
        payload: buffer.toString(),
        title: input.ssid.trim(),
        subtitle: authType,
        securityWarning: input.security == WifiSecurityType.wep
            ? 'WEP is legacy encryption; prefer WPA/WPA2/WPA3 when supported.'
            : null,
      ),
      summary: 'Wi-Fi QR generated ($authType)',
      executedAt: DateTime.now().toUtc(),
      durationMs: sw.elapsedMilliseconds,
    );
  }

  static String _escapeWifiField(String value) {
    return value
        .replaceAll(r'\', r'\\')
        .replaceAll(';', r'\;')
        .replaceAll(',', r'\,')
        .replaceAll(':', r'\:')
        .replaceAll('"', r'\"');
  }
}

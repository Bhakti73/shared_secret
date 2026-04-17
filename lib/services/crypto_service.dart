import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'dart:convert';
import 'dart:math';

class SecretShare {
  final int x;
  final Uint8List y;
  SecretShare(this.x, this.y);
}

class CryptoService {
  static final AesGcm _algorithm = AesGcm.with256bits();

  static Future<SecretBox> encrypt(Uint8List plaintext) async {
    final secretKey = await _algorithm.newSecretKey();
    final nonce = _algorithm.newNonce();
    final secretBox = await _algorithm.encrypt(plaintext, secretKey: secretKey, nonce: nonce);
    return secretBox;
  }

  static Future<Uint8List> decrypt(SecretBox secretBox, List<int> keyBytes) async {
    final secretKey = SecretKey(keyBytes);
    final plaintext = await _algorithm.decrypt(secretBox, secretKey: secretKey);
    return Uint8List.fromList(plaintext);
  }

  static List<SecretShare> shamirSplit(Uint8List secret, int parts, int threshold) {
    final field = GF256();
    final coefficients = <Uint8List>[];
    
    for (int i = 0; i < threshold - 1; i++) {
      coefficients.add(_generateRandomBytes(secret.length));
    }
    
    final shares = <SecretShare>[];
    for (int x = 1; x <= parts; x++) {
      final y = Uint8List(secret.length);
      for (int i = 0; i < secret.length; i++) {
        int value = secret[i];
        for (int j = 0; j < coefficients.length; j++) {
          value = field.add(value, field.mul(coefficients[j][i], field.pow(x, j + 1)));
        }
        y[i] = value;
      }
      shares.add(SecretShare(x, y));
    }
    return shares;
  }

  static Uint8List shamirCombine(List<SecretShare> shares) {
    if (shares.isEmpty) return Uint8List(0);
    final length = shares.first.y.length;
    final field = GF256();
    final result = Uint8List(length);
    
    for (int i = 0; i < length; i++) {
      int sum = 0;
      for (int j = 0; j < shares.length; j++) {
        int numerator = 1;
        int denominator = 1;
        for (int k = 0; k < shares.length; k++) {
          if (j != k) {
            numerator = field.mul(numerator, shares[k].x);
            denominator = field.mul(denominator, field.sub(shares[j].x, shares[k].x));
          }
        }
        sum = field.add(sum, field.mul(shares[j].y[i], field.div(numerator, denominator)));
      }
      result[i] = sum;
    }
    return result;
  }

  static Uint8List _generateRandomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(length, (_) => random.nextInt(256)));
  }

  static String computeSessionUuid(String deviceId) {
    final hourEpoch = (DateTime.now().millisecondsSinceEpoch ~/ 3600000).toString();
    final key = utf8.encode(deviceId);
    final message = utf8.encode(hourEpoch);
    final hmac = crypto.Hmac(crypto.sha256, key);
    final digest = hmac.convert(message);
    return base64Url.encode(digest.bytes).substring(0, 16);
  }

  static void secureWipe(Uint8List? data) {
    if (data != null) {
      data.fillRange(0, data.length, 0);
    }
  }
}

class GF256 {
  int add(int a, int b) => a ^ b;
  int sub(int a, int b) => a ^ b;
  int mul(int a, int b) {
    int result = 0;
    for (int i = 0; i < 8; i++) {
      if ((b & 1) != 0) result ^= a;
      bool carry = (a & 0x80) != 0;
      a <<= 1;
      if (carry) a ^= 0x1B;
      b >>= 1;
    }
    return result & 0xFF;
  }
  int div(int a, int b) {
    if (b == 0) throw ArgumentError('Division by zero');
    return mul(a, _inv(b));
  }
  int pow(int base, int exp) {
    int result = 1;
    for (int i = 0; i < exp; i++) {
      result = mul(result, base);
    }
    return result;
  }
  int _inv(int a) {
    if (a == 0) return 0;
    int result = 1;
    for (int i = 0; i < 254; i++) {
      result = mul(result, a);
    }
    return result;
  }
}

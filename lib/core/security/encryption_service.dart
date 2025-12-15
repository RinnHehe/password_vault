import 'package:encrypt/encrypt.dart';

class EncryptionService {
  // hardcoded key and IV (must be fixed, not random!)
  static final _key = Key.fromUtf8('16charslongkey!!');
  static final _iv = IV.fromUtf8('1234567890123456'); // Fixed 16-char IV

  static String encryptText(String text) {
    final encrypter = Encrypter(AES(_key));
    final encrypted = encrypter.encrypt(text, iv: _iv);
    // Store as plain Base64 (no prefix) for maximal compatibility
    return encrypted.base64;
  }

  static String decryptText(String encryptedText) {
    final encrypter = Encrypter(AES(_key));
    final value = encryptedText.startsWith('enc:')
        ? encryptedText.substring(4)
        : encryptedText;
    final decrypted = encrypter.decrypt(Encrypted.fromBase64(value), iv: _iv);
    return decrypted;
  }

  // Decrypt from raw Base64 (without 'enc:' prefix)
  static String decryptBase64(String base64) {
    final encrypter = Encrypter(AES(_key));
    final decrypted = encrypter.decrypt(Encrypted.fromBase64(base64), iv: _iv);
    return decrypted;
  }
}

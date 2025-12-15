import 'package:encrypt/encrypt.dart';

class EncryptionService {
  // hardcoded key
  static final _key = Key.fromUtf8('16charslongkey!!');
  static final _iv = IV.fromLength(16);

  static String encryptText(String text) {
    final encrypter = Encrypter(AES(_key));
    final encrypted = encrypter.encrypt(text, iv: _iv);
    return encrypted.base64;
  }

  static String decryptText(String encryptedText) {
    final encrypter = Encrypter(AES(_key));
    final decrypted = encrypter.decrypt(
      Encrypted.fromBase64(encryptedText),
      iv: _iv,
    );
    return decrypted;
  }
}

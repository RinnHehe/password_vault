# 🔐 Password Vault (Offline)

An offline-first password vault mobile application built with Flutter and SQLite.
Designed with security in mind: encrypted storage, PIN protection, and no cloud dependency.

---

## 🚀 Features

- 🔒 PIN lock (hashed with SHA-256)
- 🗄️ Offline storage using SQLite
- 🔐 AES encryption for stored passwords
- ➕ Add, ✏️ edit, 🗑️ delete vault items
- 👁️ Show / hide password
- 📋 Copy password to clipboard (auto-clear)
- ⏱️ Auto-lock when app is inactive
- ⚠️ Confirm before deleting sensitive data
- 🧼 Empty state UX for better usability

---

## 🛡️ Security Design

- PIN is **never stored in plain text**
- Passwords are encrypted using **AES symmetric encryption**
- Decryption only happens **in memory**, never saved
- No cloud sync → no external data exposure
- Forgetting PIN requires full vault reset (by design)

> ⚠️ This app intentionally does not support PIN recovery to maintain strong security guarantees.

---

## 🧱 Tech Stack

- **Flutter** (Dart)
- **SQLite** (sqflite)
- **AES Encryption** (`encrypt`)
- **Hashing** (`crypto`)
- **Local-only architecture**

---

## 📱 Screenshots

| Unlock | Vault List | Vault Detail |
|------|-----------|--------------|
| ![Unlock](screenshots/unlock.png) | ![Vault](screenshots/vault.png) | ![Detail](screenshots/detail.png) |

---

## 🧪 Development Notes

- Built and tested on Linux (desktop)
- Compatible with Android
- SQLite database stored in app sandbox
- No third-party services required

---

## 📦 APK (Debug)

You can build the debug APK locally:

```bash
flutter build apk --debug

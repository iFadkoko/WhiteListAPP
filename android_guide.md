# Panduan Menjalankan Whitelist di Android (Android Studio)

Ikuti langkah-langkah berikut untuk menjalankan aplikasi di Android:

## 1. Persiapkan Android Studio
- Pastikan Anda sudah menginstal **Android Studio** dan **Flutter SDK**.
- Buka folder proyek `c:\Coding\FLUTTER\whitelist` di Android Studio.

## 2. Nyalakan Emulator atau HP Fisik
### Menggunakan Emulator:
1. Di Android Studio, buka **Device Manager** (ikon HP kecil di kanan atas).
2. Pilih emulator yang sudah ada dan klik tombol **Play** untuk menyalakannya.
3. Tunggu sampai emulator menyala sepenuhnya (masuk ke home screen Android).

### Menggunakan HP Fisik:
1. Hubungkan HP ke laptop/PC menggunakan kabel USB.
2. Pastikan **USB Debugging** sudah aktif di menu Developer Options di HP Anda.

## 3. Jalankan Aplikasi dari Android Studio
1. Di bagian toolbar atas Android Studio, cari dropdown **Device Selector**.
2. Pilih device Anda (contoh: `sdk gphone64 x86 64` atau nama HP Anda).
3. Klik tombol **Run** (ikon segitiga hijau) atau tekan `Shift + F10`.

---

## 4. Jalankan via Command Line (Alternatif)
Jika Anda lebih suka menggunakan terminal (seperti PowerShell), gunakan Device ID yang terdeteksi:

1. Cek list device:
   ```powershell
   flutter devices
   ```
2. Jalankan menggunakan ID yang muncul (misalnya `emulator-5554`):
   ```powershell
   # Perintah yang benar:
   flutter run -d emulator-5554
   ```

> [!TIP]
> Jika Anda hanya mengetik `flutter run`, Flutter akan meminta Anda memilih jika ada lebih dari satu device yang aktif.

## Troubleshooting
- **Error: "NDK at ... did not have a source.properties file"**: Ini adalah masalah umum (NDK korup). Solusinya adalah menghapus folder NDK tersebut agar Gradle bisa men-download ulang versi yang benar.
  Jalankan perintah ini di PowerShell:
  ```powershell
  Remove-Item -Recycle -Force -Recurse "C:\Users\user\AppData\Local\Android\sdk\ndk\28.2.13676358"
  ```
- **Error: "No supported devices found"**: Pastikan emulator sudah menyala sampai ke home screen atau HP fisik sudah mengizinkan "Allow USB Debugging".
- **Error: "Target file 16 not found"**: Jangan tambahkan angka versi Android di belakang perintah `flutter run`. Gunakan Device ID atau biarkan kosong untuk memilih dari list.

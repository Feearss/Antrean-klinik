/// Pengaturan yang perlu diisi sendiri. Lihat README bagian "Kode OTP email".
class Konfig {
  /// Pengiriman kode OTP lewat EmailJS (https://www.emailjs.com, paket gratis).
  /// Biarkan kosong untuk MODE DEMO: kode OTP ditampilkan di layar, tidak
  /// dikirim ke email. Cocok untuk presentasi tanpa layanan email.
  static const emailjsServiceId = '';
  static const emailjsTemplateId = '';
  static const emailjsPublicKey = '';

  /// Opsional: "Private Key" EmailJS bila mode Strict diaktifkan.
  static const emailjsPrivateKey = '';

  static bool get otpLewatEmail =>
      emailjsServiceId.isNotEmpty &&
      emailjsTemplateId.isNotEmpty &&
      emailjsPublicKey.isNotEmpty;

  /// Masa berlaku kode OTP.
  static const masaBerlakuOtp = Duration(minutes: 5);

  /// Jeda sebelum boleh kirim ulang OTP.
  static const jedaKirimUlang = Duration(seconds: 60);
}

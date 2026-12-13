# PhotoMove

PhotoMove adalah aplikasi Mac untuk memindahkan foto dan video dari HP ke MacBook lewat Wi-Fi lokal. Tidak butuh kabel, internet, atau upload ke cloud. Tinggal scan QR dari Mac, pilih foto di HP, lalu tekan kirim.

## Cara Pakai

1. Buka `dist/PhotoMove.app`.
2. Pilih folder tujuan di aplikasi. Default-nya `~/Pictures/PhotoMove`.
3. Pastikan HP dan MacBook berada di jaringan Wi-Fi yang sama.
4. Scan QR di aplikasi PhotoMove menggunakan Kamera iPhone/Android.
5. Di HP, pilih foto/video, lalu tekan **Kirim ke Mac**.
6. File langsung tersimpan di folder yang kamu pilih.

Jika muncul izin jaringan lokal atau firewall macOS, pilih **Izinkan**.

## Fitur

- QR token sekali jalan, jadi link tidak dipakai orang lain di Wi-Fi yang sama.
- Upload banyak file sekaligus.
- Format asli tetap utuh, termasuk HEIC/JPEG/PNG dan video.
- Deteksi duplikat dengan SHA-256: kalau foto yang sama sudah ada, tidak dibuat salinan.
- Nama file tabrakan otomatis jadi `Foto (2).jpg`, dst.
- Riwayat transfer dan statistik di aplikasi Mac.
- Tidak ada file yang dikirim ke internet.

## Build dari Sumber

Butuh Swift/Swift Package Manager di macOS.

```sh
./scripts/build_app.sh
open dist/PhotoMove.app
```

## Smoke Test

Jalankan server tanpa UI:

```sh
swift run PhotoMoveHarness 8790 smoke-token
```

Kirim file uji:

```sh
curl -X POST --data-binary 'tes' 'http://127.0.0.1:8790/upload?t=smoke-token&name=tes.jpg'
```

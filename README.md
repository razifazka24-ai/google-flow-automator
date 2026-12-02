# Google Flow Batch Automator (2K)

Aplikasi desktop ringan untuk mengotomatiskan pembuatan gambar massal (*batch generate*) dari file `.txt` sekaligus mengunduh hasil resolusi **2K** secara otomatis di Google Flow.

## Download & Instalasi (1 Klik)

1. **[Download Install_Flow_Automator.bat (v1.0.0)](https://github.com/razifazka24-ai/google-flow-automator/releases/latest/download/Install_Flow_Automator.bat)**
2. Klik ganda file `Install_Flow_Automator.bat` yang sudah diunduh.
   > **Catatan Windows SmartScreen:** Jika muncul peringatan *"Windows protected your PC"*, klik **More info** → **Run anyway**. (Peringatan ini wajar karena installer berupa skrip `.bat` mandiri tanpa sertifikat berbayar; seluruh kode sumber aplikasi dapat diperiksa langsung di repository ini).
3. Pilih lokasi folder induk di komputer Anda. Installer akan otomatis membuat folder **`draft`** yang berisi aplikasi, folder hasil (`output_2k`), data login (`flow_browser_profile`), dan mengecek/menginstal kebutuhan sistem (Python, Playwright, dan Chromium) secara otomatis.
4. Setelah selesai, aplikasi dapat dibuka kapan saja melalui shortcut **Google Flow Automator** di Desktop atau file `Jalankan_Flow_Automator.bat` di dalam folder `draft`.

## Fitur Utama
* **Batch Prompt dari `.txt`**: Membaca daftar prompt secara berurutan (1 baris = 1 prompt).
* **Auto-Download 2K**: Otomatis membuka pratinjau hasil render, memilih resolusi 2K, dan menyimpan file secara urut (`001.png`, `002.png`, dst.).
* **Sesi Login Persisten**: Cukup login akun Google sekali; sesi tersimpan di dalam `draft/flow_browser_profile`.
* **Auto Resume (`checkpoint.json`)**: Melanjutkan antrean otomatis dari baris terakhir jika proses sempat dihentikan.
* **Pencatat Prompt Gagal (`failed_prompts.txt`)**: Prompt yang gagal terkirim, *render timeout*, atau gagal terunduh otomatis dicatat ke `failed_prompts.txt` (1 baris = 1 prompt) agar mudah dijalankan ulang.

## Cara Penggunaan Singkat
1. **Login & Atur Model:** Klik tombol **`1. Login & Atur Model`**, login ke akun Google Anda di browser yang terbuka, buka proyek Google Flow, atur model/rasio/jumlah hasil (`x1`), lalu klik **`Stop`** di aplikasi.
2. **Mulai Antrean:** Pilih file `.txt` berisi daftar prompt, atur jeda antar-prompt, lalu klik **`2. Mulai Antrean`**.
3. **Ulangi Prompt yang Gagal:** Jika ada gambar yang gagal diproses, cek `draft/output_2k/failed_prompts.txt`, ubah nomor awal (**No #**) agar file lama tidak tertimpa, lalu jalankan ulang file tersebut.

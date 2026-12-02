@echo off
setlocal EnableExtensions
title Installer & Launcher - Google Flow Batch Automator (2K)
color 0B

echo ========================================================================
echo         GOOGLE FLOW BATCH AUTOMATOR (2K) - INSTALLER OTOMATIS
echo ========================================================================
echo.
echo [TAHAP 1/4] Mengecek kelengkapan sistem (Python, Playwright, Browser)...
echo.

:: 1. Cek Python 3.10+
set "PY_CMD="
python -c "import sys; assert sys.version_info >= (3, 10)" >nul 2>&1
if not errorlevel 1 set "PY_CMD=python"

if not defined PY_CMD (
    py -3 -c "import sys; assert sys.version_info >= (3, 10)" >nul 2>&1
    if not errorlevel 1 set "PY_CMD=py -3"
)

if not defined PY_CMD (
    if exist "%LocalAppData%\Programs\Python\Python312\python.exe" (
        set "PY_CMD="%LocalAppData%\Programs\Python\Python312\python.exe""
    )
)

if defined PY_CMD (
    for /f "delims=" %%V in ('%PY_CMD% --version 2^>^&1') do echo   [OK] %%V terdeteksi.
) else (
    echo   [BELUM ADA] Python 3.10+ belum terinstal.
)

:: 2. Cek Browser (Edge, Chrome, Playwright Chromium)
set "HAS_EDGE=0"
if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "HAS_EDGE=1"
if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "HAS_EDGE=1"
if "%HAS_EDGE%"=="1" (
    echo   [OK] Microsoft Edge terdeteksi.
) else (
    echo   [INFO] Microsoft Edge tidak ditemukan.
)

set "HAS_CHROME=0"
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "HAS_CHROME=1"
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "HAS_CHROME=1"
if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "HAS_CHROME=1"
if "%HAS_CHROME%"=="1" (
    echo   [OK] Google Chrome terdeteksi.
) else (
    echo   [INFO] Google Chrome tidak ditemukan.
)

:: 3. Cek Library Playwright & Driver Chromium
set "HAS_PLAYWRIGHT=0"
set "HAS_CHROMIUM=0"
if defined PY_CMD (
    %PY_CMD% -c "import playwright" >nul 2>&1
    if not errorlevel 1 set "HAS_PLAYWRIGHT=1"
)

if "%HAS_PLAYWRIGHT%"=="1" (
    echo   [OK] Library Playwright terdeteksi.
    %PY_CMD% -c "import os; from playwright.sync_api import sync_playwright; p=sync_playwright().start(); exe=p.chromium.executable_path; p.stop(); assert os.path.exists(exe)" >nul 2>&1
    if not errorlevel 1 set "HAS_CHROMIUM=1"
) else (
    echo   [BELUM ADA] Library Playwright belum terinstal.
)

if "%HAS_CHROMIUM%"=="1" (
    echo   [OK] Playwright Chromium terdeteksi.
) else (
    echo   [BELUM ADA] Playwright Chromium belum terinstal.
)

echo.
echo ========================================================================
echo [TAHAP 2/4] Memilih Lokasi Induk (Otomatis Membuat Folder "draft")...
echo ========================================================================
echo Silakan pilih lokasi induk pada jendela dialog yang muncul...

set "DEFAULT_BASE=%USERPROFILE%"
set "SELECTED_DIR="
for /f "usebackq delims=" %%I in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.Form; $f.TopMost = $true; $d = New-Object System.Windows.Forms.FolderBrowserDialog; $d.Description = 'Pilih lokasi induk (sistem akan otomatis membuat folder draft di dalamnya)'; $d.SelectedPath = $env:DEFAULT_BASE; if ($d.ShowDialog($f) -eq 'OK') { Write-Output $d.SelectedPath } else { Write-Output $env:DEFAULT_BASE }"`) do set "SELECTED_DIR=%%I"

if not defined SELECTED_DIR set "SELECTED_DIR=%DEFAULT_BASE%"
if "%SELECTED_DIR:~-1%"=="\" set "SELECTED_DIR=%SELECTED_DIR:~0,-1%"

if /i "%SELECTED_DIR:~-6%"=="\draft" (
    set "INSTALL_DIR=%SELECTED_DIR%"
) else (
    set "INSTALL_DIR=%SELECTED_DIR%\draft"
)

echo   Folder instalasi aktif: %INSTALL_DIR%
echo.
echo ========================================================================
echo [TAHAP 3/4] Membuat Struktur Folder "draft" & Menginstal Komponen...
echo ========================================================================
echo.

if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
if not exist "%INSTALL_DIR%\output_2k" mkdir "%INSTALL_DIR%\output_2k"
if not exist "%INSTALL_DIR%\flow_browser_profile" mkdir "%INSTALL_DIR%\flow_browser_profile"

:: Instal Python otomatis jika belum ada
if not defined PY_CMD (
    echo [1/4] Mengunduh & menginstal Python 3.12.8 ^(harap tunggu^)...
    set "PY_INST=%TEMP%\python_312_installer.exe"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.12.8/python-3.12.8-amd64.exe' -OutFile $env:PY_INST"
    if not exist "%TEMP%\python_312_installer.exe" (
        echo [ERROR] Gagal mengunduh installer Python. Periksa koneksi internet Anda.
        pause
        exit /b 1
    )
    "%TEMP%\python_312_installer.exe" /quiet InstallAllUsers=0 PrependPath=1 Include_test=0
    del /f /q "%TEMP%\python_312_installer.exe" >nul 2>&1

    if exist "%LocalAppData%\Programs\Python\Python312\python.exe" (
        set "PATH=%LocalAppData%\Programs\Python\Python312;%LocalAppData%\Programs\Python\Python312\Scripts;%PATH%"
        set "PY_CMD="%LocalAppData%\Programs\Python\Python312\python.exe""
        echo   [OK] Python 3.12.8 berhasil diinstal.
    ) else (
        echo [ERROR] Instalasi Python gagal. Silakan instal Python 3.10+ secara manual lalu jalankan ulang file ini.
        pause
        exit /b 1
    )
) else (
    echo [1/4] Python sudah siap digunakan.
)

:: Ekstrak file aplikasi utama (flow_automator.py) ke dalam folder draft
echo [2/4] Mengekstrak seluruh file program ke "%INSTALL_DIR%"...
set "SELF_BAT=%~f0"
set "TARGET_DIR=%INSTALL_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$lines = Get-Content -LiteralPath $env:SELF_BAT -Encoding UTF8; $idx = [Array]::IndexOf($lines, '###PYTHON_CODE_START###'); if ($idx -ge 0) { $lines[($idx+1)..($lines.Length-1)] | Set-Content -LiteralPath (Join-Path $env:TARGET_DIR 'flow_automator.py') -Encoding UTF8 }"

if not exist "%INSTALL_DIR%\flow_automator.py" (
    echo [ERROR] Gagal mengekstrak flow_automator.py.
    pause
    exit /b 1
)

:: Buat contoh_prompt.txt di dalam folder draft
if not exist "%INSTALL_DIR%\contoh_prompt.txt" (
    (
        echo A futuristic minimalist workspace on a rainy night, warm desk lamp, 8k cinematic lighting
        echo A serene Japanese bamboo forest at sunrise with soft golden mist, photorealistic
        echo Isometric cozy coffee shop interior illustration, detailed warm pastel palette
    ) > "%INSTALL_DIR%\contoh_prompt.txt"
)

:: Buat file launcher harian di dalam folder draft
(
    echo @echo off
    echo setlocal
    echo cd /d "%%~dp0"
    echo set "PYW="
    echo where pythonw ^>nul 2^>^&1
    echo if not errorlevel 1 set "PYW=pythonw"
    echo if not defined PYW if exist "%%LocalAppData%%\Programs\Python\Python312\pythonw.exe" set "PYW="%%LocalAppData%%\Programs\Python\Python312\pythonw.exe""
    echo if defined PYW ^(
    echo     start "" %%PYW%% "%%~dp0flow_automator.py"
    echo ^) else ^(
    echo     python "%%~dp0flow_automator.py"
    echo ^)
) > "%INSTALL_DIR%\Jalankan_Flow_Automator.bat"

echo   [OK] Struktur folder draft, launcher, output_2k, dan profile cookies siap.

:: Instal Playwright jika belum ada
if "%HAS_PLAYWRIGHT%"=="0" (
    echo [3/4] Menginstal library Playwright...
    %PY_CMD% -m pip install --upgrade pip >nul 2>&1
    %PY_CMD% -m pip install playwright
    if errorlevel 1 (
        echo [ERROR] Gagal menginstal Playwright. Periksa koneksi internet Anda.
        pause
        exit /b 1
    )
    echo   [OK] Playwright berhasil diinstal.
) else (
    echo [3/4] Library Playwright sudah terpasang.
)

:: Instal Browser Chromium Playwright jika belum ada
if "%HAS_CHROMIUM%"=="0" (
    echo [4/4] Mengunduh & menginstal engine browser Chromium ^(harap tunggu^)...
    %PY_CMD% -m playwright install chromium
    if errorlevel 1 (
        echo [PERINGATAN] Gagal mengunduh Chromium, aplikasi tetap bisa memakai Edge/Chrome yang terinstal.
    ) else (
        echo   [OK] Chromium berhasil diinstal.
    )
) else (
    echo [4/4] Engine Chromium sudah terpasang.
)

:: Buat Shortcut di Desktop mengarah ke draft\Jalankan_Flow_Automator.bat
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ws = New-Object -ComObject WScript.Shell; $lnk = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\Google Flow Automator.lnk'); $lnk.TargetPath = Join-Path $env:TARGET_DIR 'Jalankan_Flow_Automator.bat'; $lnk.WorkingDirectory = $env:TARGET_DIR; $lnk.IconLocation = 'shell32.dll,14'; $lnk.Save()" >nul 2>&1

echo.
echo ========================================================================
echo [TAHAP 4/4] INSTALASI SELESAI!
echo ========================================================================
echo   Folder Utama   : %INSTALL_DIR%
echo   Folder Output  : %INSTALL_DIR%\output_2k
echo   Folder Cookies : %INSTALL_DIR%\flow_browser_profile
echo   Contoh Prompt  : %INSTALL_DIR%\contoh_prompt.txt
echo   Shortcut       : Desktop -^> "Google Flow Automator"
echo.

set /p "RUN_NOW=Jalankan Google Flow Automator sekarang? (Y/N, default Y): "
if /i "%RUN_NOW%"=="N" goto :END

start "" "%INSTALL_DIR%\Jalankan_Flow_Automator.bat"

:END
exit /b 0

###PYTHON_CODE_START###
import os
import json
import time
import random
import threading
import tkinter as tk
from tkinter import ttk, filedialog, messagebox, scrolledtext
from pathlib import Path
from datetime import datetime
from playwright.sync_api import sync_playwright, TimeoutError as PlaywrightTimeout


BASE_DRAFT_DIR = Path(__file__).resolve().parent


def _detect_default_browser() -> str:
    edge_paths = [
        os.path.expandvars(r"%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"),
        os.path.expandvars(r"%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"),
    ]
    if any(os.path.isfile(p) for p in edge_paths):
        return "msedge"

    chrome_paths = [
        os.path.expandvars(r"%ProgramFiles%\Google\Chrome\Application\chrome.exe"),
        os.path.expandvars(r"%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"),
        os.path.expandvars(r"%LocalAppData%\Google\Chrome\Application\chrome.exe"),
    ]
    if any(os.path.isfile(p) for p in chrome_paths):
        return "chrome"

    return "chromium"


class GoogleFlowAutomatorApp:
    def __init__(self, root: tk.Tk):
        self.root = root
        self.root.title("Google Flow Batch Automator (2K)")
        self.root.geometry("520x415")
        self.root.resizable(False, False)

        # Pastikan sub-folder di dalam draft selalu tersedia
        self.default_output_dir = BASE_DRAFT_DIR / "output_2k"
        self.profile_dir = BASE_DRAFT_DIR / "flow_browser_profile"
        self.default_output_dir.mkdir(parents=True, exist_ok=True)
        self.profile_dir.mkdir(parents=True, exist_ok=True)

        # State kontrol thread
        self.is_running = False
        self.is_paused = False
        self.stop_requested = False
        self.browser_only_mode = False

        # Variabel GUI
        self.prompt_file_var = tk.StringVar()
        self.output_dir_var = tk.StringVar(value=str(self.default_output_dir))
        self.project_url_var = tk.StringVar(value="https://flow.google.com/?hl=en")
        self.browser_var = tk.StringVar(value=_detect_default_browser())
        self.start_num_var = tk.IntVar(value=1)
        self.min_delay_var = tk.IntVar(value=10)
        self.max_delay_var = tk.IntVar(value=16)
        self.render_timeout_var = tk.IntVar(value=90)
        self.auto_download_2k_var = tk.BooleanVar(value=True)
        self.auto_resume_var = tk.BooleanVar(value=True)
        self.status_var = tk.StringVar(value="Siap — Pilih file .txt dan klik Mulai Antrean")

        self._build_ui()
        self.root.protocol("WM_DELETE_WINDOW", self._on_close)

    def _build_ui(self):
        pad = {"padx": 6, "pady": 2}

        # --- Frame 1: File & Folder ---
        frame_files = ttk.LabelFrame(self.root, text="1. Sumber & Output (Folder draft)")
        frame_files.pack(fill="x", **pad)
        frame_files.columnconfigure(1, weight=1)

        ttk.Label(frame_files, text="Prompt (.txt):").grid(row=0, column=0, sticky="w", padx=4, pady=2)
        ttk.Entry(frame_files, textvariable=self.prompt_file_var).grid(row=0, column=1, sticky="ew", padx=3, pady=2)
        ttk.Button(frame_files, text="Pilih", width=6, command=self._browse_prompt_file).grid(row=0, column=2, padx=4, pady=2)

        ttk.Label(frame_files, text="Folder 2K:").grid(row=1, column=0, sticky="w", padx=4, pady=2)
        ttk.Entry(frame_files, textvariable=self.output_dir_var).grid(row=1, column=1, sticky="ew", padx=3, pady=2)
        ttk.Button(frame_files, text="Pilih", width=6, command=self._browse_output_dir).grid(row=1, column=2, padx=4, pady=2)

        ttk.Label(frame_files, text="URL Flow:").grid(row=2, column=0, sticky="w", padx=4, pady=2)
        ttk.Entry(frame_files, textvariable=self.project_url_var).grid(row=2, column=1, columnspan=2, sticky="ew", padx=3, pady=2)

        # --- Frame 2: Pengaturan Eksekusi ---
        frame_cfg = ttk.LabelFrame(self.root, text="2. Pengaturan")
        frame_cfg.pack(fill="x", **pad)

        row0 = ttk.Frame(frame_cfg)
        row0.pack(fill="x", padx=4, pady=2)
        ttk.Label(row0, text="Browser:").pack(side="left")
        ttk.Combobox(row0, textvariable=self.browser_var, values=["msedge", "chrome", "chromium"], width=9, state="readonly").pack(side="left", padx=(3, 10))

        ttk.Label(row0, text="No #:").pack(side="left")
        ttk.Spinbox(row0, from_=1, to=99999, textvariable=self.start_num_var, width=6).pack(side="left", padx=(3, 10))

        ttk.Label(row0, text="Timeout (dtk):").pack(side="left")
        ttk.Spinbox(row0, from_=30, to=300, textvariable=self.render_timeout_var, width=5).pack(side="left", padx=(3, 0))

        row1 = ttk.Frame(frame_cfg)
        row1.pack(fill="x", padx=4, pady=2)
        ttk.Label(row1, text="Jeda (dtk):").pack(side="left")
        ttk.Spinbox(row1, from_=3, to=120, textvariable=self.min_delay_var, width=4).pack(side="left", padx=(3, 2))
        ttk.Label(row1, text="-").pack(side="left")
        ttk.Spinbox(row1, from_=5, to=180, textvariable=self.max_delay_var, width=4).pack(side="left", padx=(2, 10))

        ttk.Checkbutton(row1, text="Auto 2K", variable=self.auto_download_2k_var).pack(side="left", padx=(0, 8))
        ttk.Checkbutton(row1, text="Auto Resume", variable=self.auto_resume_var).pack(side="left")

        # --- Frame 3: Tombol Kontrol ---
        frame_ctrl = ttk.Frame(self.root)
        frame_ctrl.pack(fill="x", padx=6, pady=3)

        self.btn_login = ttk.Button(frame_ctrl, text="1. Login & Atur Model", command=self._start_login_only)
        self.btn_login.pack(side="left", padx=(0, 4))

        self.btn_start = ttk.Button(frame_ctrl, text="2. Mulai Antrean", command=self._start_queue)
        self.btn_start.pack(side="left", padx=4)

        self.btn_pause = ttk.Button(frame_ctrl, text="Jeda", width=8, command=self._toggle_pause, state="disabled")
        self.btn_pause.pack(side="left", padx=4)

        self.btn_stop = ttk.Button(frame_ctrl, text="Stop", width=7, command=self._stop_queue, state="disabled")
        self.btn_stop.pack(side="left", padx=4)

        # --- Progress Bar & Status ---
        frame_prog = ttk.Frame(self.root)
        frame_prog.pack(fill="x", padx=6, pady=1)

        self.progress = ttk.Progressbar(frame_prog, mode="determinate")
        self.progress.pack(fill="x", pady=2)
        ttk.Label(frame_prog, textvariable=self.status_var, font=("Segoe UI", 8, "bold")).pack(anchor="w")

        # --- Frame 4: Log Aktivitas ---
        frame_log = ttk.LabelFrame(self.root, text="Log Aktivitas")
        frame_log.pack(fill="both", expand=True, padx=6, pady=(2, 6))

        self.log_box = scrolledtext.ScrolledText(
            frame_log, height=8, font=("Consolas", 8), state="disabled", bg="#141417", fg="#e4e4e7"
        )
        self.log_box.pack(fill="both", expand=True, padx=4, pady=4)

    def _log(self, msg: str):
        ts = datetime.now().strftime("%H:%M:%S")
        line = f"[{ts}] {msg}\n"

        def append():
            self.log_box.configure(state="normal")
            self.log_box.insert("end", line)
            self.log_box.see("end")
            self.log_box.configure(state="disabled")

        self.root.after(0, append)

    def _set_status(self, text: str):
        self.root.after(0, lambda: self.status_var.set(text))

    def _set_progress(self, current: int, total: int):
        def update():
            self.progress["maximum"] = max(total, 1)
            self.progress["value"] = current

        self.root.after(0, update)

    def _browse_prompt_file(self):
        path = filedialog.askopenfilename(
            initialdir=str(BASE_DRAFT_DIR),
            filetypes=[("Text Files", "*.txt"), ("All Files", "*.*")]
        )
        if path:
            self.prompt_file_var.set(path)

    def _browse_output_dir(self):
        path = filedialog.askdirectory(initialdir=str(BASE_DRAFT_DIR))
        if path:
            self.output_dir_var.set(path)

    def _update_buttons(self, running: bool):
        def apply():
            self.btn_login.configure(state="disabled" if running else "normal")
            self.btn_start.configure(state="disabled" if running else "normal")
            self.btn_pause.configure(state="normal" if running else "disabled", text="Jeda")
            self.btn_stop.configure(state="normal" if running else "disabled")

        self.root.after(0, apply)

    def _start_login_only(self):
        if self.is_running:
            return
        self.is_running = True
        self.stop_requested = False
        self.browser_only_mode = True
        self._update_buttons(True)
        threading.Thread(target=self._worker, daemon=True).start()

    def _start_queue(self):
        if self.is_running:
            return
        prompt_path = self.prompt_file_var.get().strip()
        if not prompt_path or not os.path.isfile(prompt_path):
            messagebox.showerror("Error", "Pilih file .txt berisi daftar prompt terlebih dahulu.")
            return

        self.is_running = True
        self.is_paused = False
        self.stop_requested = False
        self.browser_only_mode = False
        self._update_buttons(True)
        threading.Thread(target=self._worker, daemon=True).start()

    def _toggle_pause(self):
        self.is_paused = not self.is_paused
        if self.is_paused:
            self.btn_pause.configure(text="Lanjut")
            self._log("⏸ Antrean dijeda oleh pengguna.")
            self._set_status("Dijeda")
        else:
            self.btn_pause.configure(text="Jeda")
            self._log("▶ Antrean dilanjutkan.")

    def _stop_queue(self):
        self.stop_requested = True
        self.is_paused = False
        self._log("⏹ Menghentikan antrean dan menutup browser...")
        self._set_status("Menghentikan...")

    def _on_close(self):
        self.stop_requested = True
        self.root.destroy()

    def _ensure_english_url(self, url: str) -> str:
        url = url.strip() or "https://flow.google.com/?hl=en"
        if "hl=en" not in url:
            sep = "&" if "?" in url else "?"
            url = f"{url}{sep}hl=en"
        return url

    def _load_prompts(self, filepath: str) -> list[str]:
        with open(filepath, "r", encoding="utf-8") as f:
            lines = [line.strip() for line in f if line.strip()]
        return lines

    def _load_checkpoint(self, output_dir: Path, prompt_file: str) -> int:
        cp_file = output_dir / "checkpoint.json"
        if cp_file.exists():
            try:
                data = json.loads(cp_file.read_text(encoding="utf-8"))
                if data.get("prompt_file") == os.path.abspath(prompt_file):
                    return int(data.get("next_index", 0))
            except Exception:
                pass
        return 0

    def _save_checkpoint(self, output_dir: Path, prompt_file: str, next_index: int):
        cp_file = output_dir / "checkpoint.json"
        data = {
            "prompt_file": os.path.abspath(prompt_file),
            "next_index": next_index,
            "updated_at": datetime.now().isoformat()
        }
        cp_file.write_text(json.dumps(data, indent=2), encoding="utf-8")

    def _record_failed_prompt(self, output_dir: Path, prompt_text: str, reason: str):
        """Simpan prompt yang gagal ke failed_prompts.txt (1 baris = 1 prompt, tanpa duplikat)."""
        failed_file = output_dir / "failed_prompts.txt"
        clean_prompt = prompt_text.strip()
        if not clean_prompt:
            return

        existing = set()
        if failed_file.exists():
            try:
                existing = {
                    line.strip()
                    for line in failed_file.read_text(encoding="utf-8").splitlines()
                    if line.strip()
                }
            except Exception:
                pass

        if clean_prompt not in existing:
            with open(failed_file, "a", encoding="utf-8") as f:
                f.write(clean_prompt + "\n")

        self._log(f"📝 Prompt gagal dicatat ke failed_prompts.txt ({reason})")

    def _dismiss_overlays(self, page):
        """Tutup cdk-overlay-backdrop atau dropdown menu yang menghalangi klik."""
        try:
            has_overlay = page.evaluate("""() => {
                return Boolean(document.querySelector('.cdk-overlay-backdrop-showing, .cdk-overlay-pane'));
            }""")
            if has_overlay:
                page.keyboard.press("Escape")
                time.sleep(0.4)
        except Exception:
            pass

    def _ensure_gallery_view(self, page):
        """Pastikan layar berada di galeri proyek, bukan terjebak di tampilan edit gambar tunggal."""
        for _ in range(3):
            self._dismiss_overlays(page)
            back_btn = page.evaluate_handle("""() => {
                const walk = (root) => {
                    const icons = root.querySelectorAll('mat-icon, span');
                    for (const ic of icons) {
                        if ((ic.textContent || '').trim() === 'arrow_back') {
                            const btn = ic.closest('button, [role="button"], a') || ic;
                            const r = btn.getBoundingClientRect();
                            if (r.width > 0 && r.height > 0 && r.left < 120 && r.top < 120) return btn;
                        }
                    }
                    for (const el of root.querySelectorAll('*')) {
                        if (el.shadowRoot) {
                            const found = walk(el.shadowRoot);
                            if (found) return found;
                        }
                    }
                    return null;
                };
                return walk(document);
            }""")
            elem = back_btn.as_element()
            if elem:
                self._log("↩ Terdeteksi pratinjau gambar terbuka — kembali ke galeri...")
                try:
                    elem.click(force=True, timeout=5000)
                except Exception:
                    try:
                        page.go_back(wait_until="domcontentloaded", timeout=5000)
                    except Exception:
                        pass
                time.sleep(1.5)
            else:
                break

    def _get_visible_image_srcs(self, page) -> set[str]:
        srcs = page.evaluate("""() => {
            const out = [];
            const walk = (root) => {
                for (const img of root.querySelectorAll('img')) {
                    const r = img.getBoundingClientRect();
                    if (r.width >= 110 && r.height >= 110 && img.src) {
                        out.push(img.src);
                    }
                }
                for (const el of root.querySelectorAll('*')) {
                    if (el.shadowRoot) walk(el.shadowRoot);
                }
            };
            walk(document);
            return out;
        }""")
        return set(srcs)

    def _fill_prompt_and_submit(self, page, prompt_text: str) -> bool:
        self._dismiss_overlays(page)
        input_handle = page.evaluate_handle("""() => {
            const walk = (root) => {
                const cands = root.querySelectorAll('textarea, [contenteditable="true"], [role="textbox"]');
                for (const el of cands) {
                    const r = el.getBoundingClientRect();
                    if (r.width >= 120 && r.height >= 18) return el;
                }
                for (const el of root.querySelectorAll('*')) {
                    if (el.shadowRoot) {
                        const found = walk(el.shadowRoot);
                        if (found) return found;
                    }
                }
                return null;
            };
            return walk(document);
        }""")
        input_el = input_handle.as_element()
        if not input_el:
            self._log("❌ Kotak input prompt tidak ditemukan.")
            return False

        input_el.click(force=True)
        time.sleep(0.3)
        page.keyboard.press("Control+A")
        page.keyboard.press("Backspace")
        time.sleep(0.2)
        page.keyboard.insert_text(prompt_text)
        time.sleep(1.2)

        submit_handle = page.evaluate_handle("""() => {
            const walk = (root) => {
                const btns = root.querySelectorAll('flow-generate-icon-button button');
                for (const btn of btns) {
                    const host = btn.closest('flow-generate-icon-button');
                    const disabled = btn.disabled || btn.getAttribute('aria-disabled') === 'true' || (host && host.hasAttribute('disabled'));
                    const r = btn.getBoundingClientRect();
                    if (!disabled && r.width > 0 && r.height > 0) return btn;
                }
                for (const el of root.querySelectorAll('*')) {
                    if (el.shadowRoot) {
                        const found = walk(el.shadowRoot);
                        if (found) return found;
                    }
                }
                return null;
            };
            return walk(document);
        }""")
        submit_el = submit_handle.as_element()
        if not submit_el:
            self._log("❌ Tombol kirim (flow-generate-icon-button) tidak aktif.")
            return False

        submit_el.click()
        return True

    def _wait_for_new_image(self, page, old_srcs: set[str], timeout_sec: int) -> str | None:
        deadline = time.time() + timeout_sec
        while time.time() < deadline:
            if self.stop_requested:
                return None

            new_src = page.evaluate("""(oldList) => {
                const oldSet = new Set(oldList);
                const walk = (root) => {
                    for (const img of root.querySelectorAll('img')) {
                        const r = img.getBoundingClientRect();
                        if (r.width >= 110 && r.height >= 110 && img.complete && img.naturalWidth >= 256 && img.src && !oldSet.has(img.src)) {
                            return img.src;
                        }
                    }
                    for (const el of root.querySelectorAll('*')) {
                        if (el.shadowRoot) {
                            const found = walk(el.shadowRoot);
                            if (found) return found;
                        }
                    }
                    return null;
                };
                return walk(document);
            }""", list(old_srcs))

            if new_src:
                return new_src
            time.sleep(1.5)
        return None

    def _find_preview_download_trigger(self, page):
        """Cari tombol Download langsung di bilah pratinjau (atau tombol More jika tersembunyi)."""
        dl_el = page.evaluate_handle("""() => {
            const walk = (root) => {
                const btns = root.querySelectorAll('button, [role="button"], a');
                for (const btn of btns) {
                    const r = btn.getBoundingClientRect();
                    if (r.width === 0 || r.height === 0) continue;
                    const aria = (btn.getAttribute('aria-label') || btn.getAttribute('title') || '').toLowerCase();
                    const txt = (btn.innerText || btn.textContent || '').toLowerCase();
                    if (aria.includes('download') || txt.includes('download') || txt.includes('file_download')) {
                        return btn;
                    }
                }
                for (const el of root.querySelectorAll('*')) {
                    if (el.shadowRoot) {
                        const found = walk(el.shadowRoot);
                        if (found) return found;
                    }
                }
                return null;
            };
            return walk(document);
        }""").as_element()

        if dl_el:
            return dl_el, "download"

        more_el = page.evaluate_handle("""() => {
            const walk = (root) => {
                const btns = root.querySelectorAll('button, [role="button"]');
                for (const btn of btns) {
                    const r = btn.getBoundingClientRect();
                    if (r.width === 0 || r.height === 0 || r.top > 150) continue;
                    const aria = (btn.getAttribute('aria-label') || btn.getAttribute('title') || '').toLowerCase();
                    const txt = (btn.innerText || btn.textContent || '').trim().toLowerCase();
                    if (aria.includes('more') || aria.includes('option') || txt.includes('more_vert')) {
                        return btn;
                    }
                }
                for (const el of root.querySelectorAll('*')) {
                    if (el.shadowRoot) {
                        const found = walk(el.shadowRoot);
                        if (found) return found;
                    }
                }
                return null;
            };
            return walk(document);
        }""").as_element()

        if more_el:
            return more_el, "more"

        return None, None

    def _click_2k_from_overlay(self, page) -> bool:
        """Baca isi menu .cdk-overlay-pane yang terbuka dan klik opsi 2K."""
        menu_texts = page.evaluate("""() => {
            const panes = document.querySelectorAll('.cdk-overlay-pane');
            const out = [];
            for (const pane of panes) {
                const items = pane.querySelectorAll('button, [role="menuitem"], [role="option"], mat-option, a, li');
                for (const el of items) {
                    const r = el.getBoundingClientRect();
                    if (r.width === 0 || r.height === 0) continue;
                    const t = (el.innerText || el.textContent || '').replace(/\\s+/g, ' ').trim();
                    if (t) out.push(t);
                }
            }
            return out;
        }""")

        if not menu_texts:
            return False

        self._log(f"📋 Opsi menu terdeteksi: {menu_texts}")

        has_resolution_choice = any(
            any(k in t.lower() for k in ("2k", "1k", "2048", "1024", "upscale", "original"))
            for t in menu_texts
        )
        if not has_resolution_choice:
            dl_sub = page.evaluate_handle("""() => {
                const panes = document.querySelectorAll('.cdk-overlay-pane');
                for (let i = panes.length - 1; i >= 0; i--) {
                    const items = panes[i].querySelectorAll('button, [role="menuitem"], [role="option"], mat-option, a, li');
                    for (const el of items) {
                        const r = el.getBoundingClientRect();
                        if (r.width === 0 || r.height === 0) continue;
                        const txt = (el.innerText || el.textContent || '').toLowerCase();
                        if (txt.includes('download') || txt.includes('unduh')) return el;
                    }
                }
                return null;
            }""").as_element()
            if dl_sub:
                dl_sub.click()
                time.sleep(0.9)

        opt_2k = page.evaluate_handle("""() => {
            const panes = document.querySelectorAll('.cdk-overlay-pane');
            for (let i = panes.length - 1; i >= 0; i--) {
                const items = panes[i].querySelectorAll('button, [role="menuitem"], [role="option"], mat-option, a, li');
                let validCount = 0;
                let secondItem = null;
                for (const el of items) {
                    const r = el.getBoundingClientRect();
                    if (r.width === 0 || r.height === 0) continue;
                    validCount++;
                    if (validCount === 2) secondItem = el;
                    const txt = (el.innerText || el.textContent || '').toLowerCase();
                    const aria = (el.getAttribute('aria-label') || '').toLowerCase();
                    if (txt.includes('2k') || txt.includes('2048') || txt.includes('upscale') || txt.includes('high') || aria.includes('2k')) {
                        return el;
                    }
                }
                if (secondItem) return secondItem;
            }
            return null;
        }""").as_element()

        if opt_2k:
            self._log("✨ Memilih opsi resolusi 2K...")
            opt_2k.click()
            return True

        return False

    def _download_2k_image(self, page, target_src: str, save_path_no_ext: Path) -> bool:
        try:
            img_handle = page.evaluate_handle("""(targetSrc) => {
                const walk = (root) => {
                    for (const img of root.querySelectorAll('img')) {
                        if (img.src === targetSrc) return img;
                    }
                    for (const el of root.querySelectorAll('*')) {
                        if (el.shadowRoot) {
                            const found = walk(el.shadowRoot);
                            if (found) return found;
                        }
                    }
                    return null;
                };
                return walk(document);
            }""", target_src)

            img_el = img_handle.as_element()
            if not img_el:
                self._log("⚠ Kartu gambar tidak dapat diklik untuk unduhan 2K.")
                return False

            img_el.click()
            time.sleep(2.0)

            trigger_el, _ = self._find_preview_download_trigger(page)
            if not trigger_el:
                self._log("⚠ Tombol Download tidak ditemukan di tampilan pratinjau.")
                self._ensure_gallery_view(page)
                return False

            with page.expect_download(timeout=60000) as download_info:
                trigger_el.click()
                time.sleep(1.2)
                self._click_2k_from_overlay(page)

            download = download_info.value
            ext = Path(download.suggested_filename).suffix or ".png"
            final_path = save_path_no_ext.with_suffix(ext)
            download.save_as(str(final_path))
            self._log(f"💾 Tersimpan 2K: {final_path.name}")

            time.sleep(1.0)
            self._ensure_gallery_view(page)
            return True

        except PlaywrightTimeout:
            self._log("⚠ Timeout 60 detik saat menunggu file unduhan 2K.")
            self._ensure_gallery_view(page)
            return False
        except Exception as e:
            self._log(f"⚠ Gagal mengunduh 2K: {e}")
            self._ensure_gallery_view(page)
            return False

    def _worker(self):
        self.profile_dir.mkdir(parents=True, exist_ok=True)
        browser_channel = self.browser_var.get()
        target_url = self._ensure_english_url(self.project_url_var.get())

        playwright = None
        context = None
        try:
            self._log(f"🚀 Membuka {browser_channel.upper()} (cookies tersimpan di draft\\flow_browser_profile)...")
            playwright = sync_playwright().start()
            launch_kwargs = {
                "user_data_dir": str(self.profile_dir),
                "headless": False,
                "accept_downloads": True,
                "viewport": None,
                "args": [
                    "--start-maximized",
                    "--disable-blink-features=AutomationControlled"
                ]
            }
            if browser_channel in ("msedge", "chrome"):
                launch_kwargs["channel"] = browser_channel

            context = playwright.chromium.launch_persistent_context(**launch_kwargs)

            page = context.pages[0] if context.pages else context.new_page()
            page.goto(target_url, wait_until="domcontentloaded")

            if self.browser_only_mode:
                self._set_status("Mode Login — Atur model (Nano Banana 2.1, 4:3, x1) lalu klik Stop")
                self._log("ℹ Login akun Google, buka proyek Flow, atur model = Nano Banana 2.1, rasio = 4:3, jumlah = x1.")
                self._log("ℹ Klik tombol 'Stop' di aplikasi ini jika sudah selesai mengatur.")
                while not self.stop_requested:
                    time.sleep(0.5)
                return

            # --- Mode Eksekusi Antrean ---
            prompt_file = self.prompt_file_var.get().strip()
            output_dir = Path(self.output_dir_var.get().strip())
            output_dir.mkdir(parents=True, exist_ok=True)

            prompts = self._load_prompts(prompt_file)
            total = len(prompts)
            if total == 0:
                self._log("❌ File .txt kosong.")
                return

            start_idx = 0
            if self.auto_resume_var.get():
                start_idx = self._load_checkpoint(output_dir, prompt_file)
                if start_idx > 0:
                    self._log(f"📌 Melanjutkan dari checkpoint: baris ke-{start_idx + 1} dari {total}")

            self._log("⏳ Menunggu halaman proyek Google Flow siap (5 detik)...")
            time.sleep(5.0)
            self._ensure_gallery_view(page)

            base_num = self.start_num_var.get()
            min_delay = min(self.min_delay_var.get(), self.max_delay_var.get())
            max_delay = max(self.min_delay_var.get(), self.max_delay_var.get())
            render_timeout = self.render_timeout_var.get()
            failed_count = 0

            for idx in range(start_idx, total):
                while self.is_paused and not self.stop_requested:
                    time.sleep(0.5)
                if self.stop_requested:
                    break

                file_num = base_num + idx
                prompt_text = prompts[idx]
                self._set_progress(idx, total)
                self._set_status(f"Memproses #{file_num:03d} ({idx + 1}/{total})")
                self._log(f"▶ [{idx + 1}/{total}] Mengirim prompt #{file_num:03d}: {prompt_text[:55]}...")

                self._ensure_gallery_view(page)
                old_srcs = self._get_visible_image_srcs(page)

                if not self._fill_prompt_and_submit(page, prompt_text):
                    self._log(f"⚠ Gagal mengirim prompt #{file_num:03d}, mencoba ulang 1x...")
                    time.sleep(3.0)
                    self._ensure_gallery_view(page)
                    if not self._fill_prompt_and_submit(page, prompt_text):
                        self._log(f"❌ Melewati prompt #{file_num:03d}.")
                        self._record_failed_prompt(output_dir, prompt_text, "Gagal kirim prompt")
                        failed_count += 1
                        self._save_checkpoint(output_dir, prompt_file, idx + 1)
                        self._set_progress(idx + 1, total)
                        continue

                self._log("⏳ Menunggu proses render gambar selesai...")
                new_src = self._wait_for_new_image(page, old_srcs, render_timeout)
                if self.stop_requested:
                    break
                if not new_src:
                    self._log(f"⚠ Render timeout untuk #{file_num:03d}.")
                    self._record_failed_prompt(output_dir, prompt_text, "Render timeout")
                    failed_count += 1
                    self._save_checkpoint(output_dir, prompt_file, idx + 1)
                    self._set_progress(idx + 1, total)
                    continue

                self._log(f"✅ Gambar #{file_num:03d} selesai dirender.")

                if self.auto_download_2k_var.get():
                    time.sleep(1.5)
                    save_target = output_dir / f"{file_num:03d}"
                    dl_ok = self._download_2k_image(page, new_src, save_target)
                    if not dl_ok and not self.stop_requested:
                        self._record_failed_prompt(output_dir, prompt_text, "Gagal unduh 2K")
                        failed_count += 1

                self._save_checkpoint(output_dir, prompt_file, idx + 1)
                self._set_progress(idx + 1, total)

                if idx + 1 < total and not self.stop_requested:
                    wait_s = random.randint(min_delay, max_delay)
                    self._log(f"⏱ Jeda acak {wait_s} detik sebelum prompt berikutnya...")
                    for _ in range(wait_s * 2):
                        if self.stop_requested:
                            break
                        while self.is_paused and not self.stop_requested:
                            time.sleep(0.5)
                        time.sleep(0.5)

            if not self.stop_requested:
                if failed_count > 0:
                    failed_path = output_dir / "failed_prompts.txt"
                    self._log(f"🎉 Selesai! {failed_count} prompt gagal disimpan di: {failed_path}")
                    self._set_status(f"Selesai ({failed_count} gagal — cek failed_prompts.txt)")
                else:
                    self._log("🎉 Seluruh antrean prompt selesai tanpa ada yang gagal!")
                    self._set_status("Selesai!")

        except Exception as e:
            self._log(f"❌ Error sistem: {e}")
            self._set_status("Terjadi error")
        finally:
            if context:
                try:
                    context.close()
                except Exception:
                    pass
            if playwright:
                try:
                    playwright.stop()
                except Exception:
                    pass
            self.is_running = False
            self._update_buttons(False)


if __name__ == "__main__":
    root = tk.Tk()
    app = GoogleFlowAutomatorApp(root)
    root.mainloop()
# Pengembangan lokal

1. Buka root yang memiliki pubspec.yaml di VS Code. Pilih Flutter 3.35.7 melalui Flutter: Change SDK. Pastikan flutter --version dan dart --version menunjukkan SDK yang sama dengan ekstensi. Gunakan JDK 17 atau 21, SDK Android platform 36 dan NDK 27.0.12077973.
2. Jalankan Terminal → Run Task → Ludo • Setup. Beri izin debugging USB pada HP, periksa flutter devices, pilih perangkat di bilah status dan tekan F5. Gunakan Ludo • Profile untuk DevTools.
3. Jalankan run_tests.bat, check_quality.bat atau tugas individual. Siapkan Python dan FFmpeg untuk audit audio. Untuk APK gunakan build_android.bat atau build_release.bat. Periksa build/app/outputs/flutter-apk. Lihat RELEASE.md.
4. Tinjau git status --short, git diff --stat, git diff --check dan berkas baru sebelum menambahkannya. Contoh alur pemilik dari root setelah verifikasi berikut memakai cabang kerja baru.

```sh
git switch -c feature/stabilize-android
git add -p
git add android packages/azurium_ui lib test integration_test tools docs assets/audio/sfx pubspec.lock .github .vscode *.bat
git diff --cached --stat
git diff --cached
git commit -m "feat: stabilize offline turns and verify Android releases"
git push -u origin feature/stabilize-android
```

Periksa sisa perubahan dengan git status. Buka PR ke main. Jangan kirim kredensial atau hasil build ke Git.

# Put the project on GitHub and preview edits

## 1. Create your repository

Download and unzip the archive. Create an empty GitHub repository named `campus-access` (private is fine). Do not initialize it with a README, since this folder already has one. Open the unzipped campus_access folder in VS Code and open Terminal → New Terminal.

```sh
git init
git add .
git commit -m "Add Flutter accessibility prototype"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/campus-access.git
git push -u origin main
```

Replace YOUR_USERNAME. Sign in through GitHub's authentication prompt; do not put a password/token in source files. GitHub Desktop's Add Local Repository → Publish Repository is an alternative. Upload the extracted files, not the ZIP. `pubspec.yaml`, `lib`, and `web` belong at the repository root. Include hidden `.github`, `.devcontainer`, and `.gitignore` files. After the first successful `flutter pub get`, commit `pubspec.lock` to pin dependencies for teammates.

## 2. Edit and preview entirely in the browser

On GitHub select Code → Codespaces → Create codespace on main. The included dev container installs the official Flutter SDK and dependencies. First setup may take several minutes; Codespaces availability and usage allowances depend on your account. Open a fresh terminal after setup:

```sh
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

Open the PORTS panel, find 8080, and choose Open in Browser. Keep the port private. Put the editor and preview side by side. Open a file under lib/pages, edit it, and save. With the web-server device, use `R` in the Flutter terminal and refresh the preview if changes do not appear. This is a reliable restart workflow; do not assume every browser edit automatically hot reloads. For smoother hot reload use local VS Code with Chrome.

If Flutter is not found, run `source ~/.bashrc`. If setup failed, rerun `bash scripts/setup_codespace.sh` and inspect the error. If the preview is unavailable, check the Flutter process is still running and port 8080 is forwarded. If the map is blank, check network/tile access; View All still provides the text view.

## 3. Save browser edits back to GitHub

In Codespaces, open Source Control, review the diff, stage changes, enter a commit message, and commit. Use Sync Changes/Push. Or:

```sh
git add .
git commit -m "Update report screen"
git push
```

A Codespace is a running development environment. The ordinary GitHub file editor and github.dev edit code but do not run Flutter. Committing through GitHub does not automatically change an already-running Codespace: save/commit local work, then pull the latest changes and restart the preview.

## 4. Work as a team

Invite collaborators in repository Settings. Each teammate can use their own branch:

```sh
git switch -c improve-report-page
# Edit and check your changes.
git add .
git commit -m "Improve report form"
git push -u origin improve-report-page
```

Open a pull request and let another teammate review it. The included check workflow runs on pushes and PRs; click Actions to inspect failures. This workflow validates and builds, but does not deploy a public website. A Codespaces preview stops when the Codespace stops. Delete/stop unused Codespaces to manage usage.

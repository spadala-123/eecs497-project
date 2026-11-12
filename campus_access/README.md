cd campus_access
bash scripts/setup_codespace.sh

source ~/.bashrc
flutter --version

flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

Then click Ports → 8080 → Open in Browser.

in order to commit!
git add .
git commit -m "Update report screen"
git push
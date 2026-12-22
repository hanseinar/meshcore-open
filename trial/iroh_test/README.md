# MeshCore Fjerntest

Prøver om en mobil når en PC hjemme med iroh, uten VPN og portåpning. Sender
bare nummererte testpakker, ingen radiodata. Skal ikke flettes inn i `hes`.

- `lib/link.dart`: nettdelen, ren Dart
- `lib/main.dart`: PC-siden (QR-kode) og mobilsiden (skanner)
- `tool/peer.dart`: samme test uten vindu, brukt i GitHub Actions
- Plattformmappene lages av `flutter create` i `.github/workflows/iroh-test-app.yml`

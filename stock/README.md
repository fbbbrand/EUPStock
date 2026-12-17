# Stock Europrod (scan)

Outil autonome de gestion de stock par scan, non relié à Europrod SI.

- Page : `stock/index.html` (servie par GitHub Pages à `/EUPStock/stock/`).
- Scan : caméra en direct (QR LoRaWAN `LW:D0:…`, DevEUI, codes-barres), douchette en mode clavier, photo ou saisie.
- Modèle : un produit = un modèle (code-barres de la boîte, identique sur toutes les boîtes) ; chaque boîte = une unité, avec un n° de série facultatif (scanné au dos juste après la boîte).
- Données : base Supabase partagée (projet « eupstock », région Paris), schéma dans `supabase/schema.sql`. Accès sans compte, par un code d'équipe saisi une fois par appareil (en-tête `x-stock-code`, vérifié par les règles RLS ; seule son empreinte SHA-256 est stockée, dans un schéma non exposé). La clé publiable Supabase dans la page est publique par conception. Cache local et file d'attente hors ligne ; sauvegarde et restauration en .json depuis l'onglet Sauvegarde.
- Lecteur de codes : zxing-wasm 3.1.8 (zxing-cpp en WebAssembly, MIT/Apache-2.0), copié dans `lib/`, et BarcodeDetector natif quand le navigateur l’a.

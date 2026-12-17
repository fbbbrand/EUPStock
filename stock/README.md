# Stock Europrod (scan)

Outil autonome de gestion de stock par scan, non relié à Europrod SI.

- Page : `stock/index.html` (servie par GitHub Pages à `/EUPStock/stock/`).
- Scan : caméra en direct (QR LoRaWAN `LW:D0:…`, DevEUI, codes-barres), douchette en mode clavier, photo ou saisie.
- Modèle : un produit = un modèle (code-barres de la boîte, identique sur toutes les boîtes) ; chaque boîte = une unité, avec un n° de série facultatif (scanné au dos juste après la boîte).
- Données : enregistrées dans le navigateur de l'appareil (localStorage). Sauvegarde et restauration en .json depuis l'onglet Sauvegarde.
- Lecteur de codes : zxing-wasm 3.1.8 (zxing-cpp en WebAssembly, MIT/Apache-2.0), copié dans `lib/`, et BarcodeDetector natif quand le navigateur l’a.

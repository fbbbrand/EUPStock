# Stock Europrod (scan)

Outil autonome de gestion de stock par scan, non relié à Europrod SI.

- Page : `stock/index.html` (servie par GitHub Pages à `/VisuTemp/stock/`).
- Scan : caméra en direct (QR LoRaWAN `LW:D0:…`, DevEUI, codes-barres), douchette en mode clavier, photo ou saisie.
- Données : enregistrées dans le navigateur de l'appareil (localStorage). Sauvegarde et restauration en .json depuis l'onglet Sauvegarde.
- Lecteur de codes : html5-qrcode 2.3.8 (Apache-2.0), copié dans `lib/`.

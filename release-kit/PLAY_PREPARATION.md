# Corpo Umano — Release Kit burocratico Google Play

PDF checklist App Factory 09/12/2026, sez. 1–12; sorgente `bbc26006a99c4a4c1c3190b5cd368cbdf878ba0a`. Il workflow `.github/workflows/build-apk.yml` invoca `flutter create --platforms=android --org com.riccardopinato --project-name edu_01 .`, generando l'application ID **`com.riccardopinato.edu_01`**; deve essere controllato nel Gradle e nel candidato firmato e mantenuto stabile.

## Obblighi specifici
- [ ] Contenuti anatomici, modelli e immagini: attribuzioni/licenze commerciali e controllo specialistico su accuratezza/differenze di specie/termini medici.
- [ ] Non presentare l'atlante didattico come dispositivo medico, diagnosi, terapia o servizio clinico; valutare se le funzioni correnti rientrano nella dichiarazione Play Health apps.
- [ ] Pubspec `0.32.0+32`, README cita ancora 0.18: far corrispondere release identity a quella davvero costruita.
- [ ] Nessun Ads/Play Billing/autenticazione dichiarato nella baseline controllata; la presenza di modulo chiamato exam_pro non prova un acquisto integrato.
- [ ] Binari asset da workflow: verificare licenze prima della distribuzione offline e tecniche di compressione/dimensione.

## Requisiti standard
- [ ] Developer/trader/merchant, fisco, contatto, categoria, prezzo e target audience approvati dall'owner.
- [ ] Target API 36 secondo policy 2026, firma AAB/upload key, SHA artifact, merged manifest e librerie 16KB se native.
- [ ] Privacy HTML HTTPS e accessibile in-app, Data Safety nel portale secondo SDK e trattamento dati REALI.
- [ ] Listing vero, icon 512, feature 1024x500, screenshot Android reali, QA device, track Internal Testing, closed test se applicabile.

**0 PASS verificati**; flag dichiarati da sorgente {"accounts":false,"ads":false,"in_app_purchases":false,"cloud_sync":false,"foreground_service":false,"sensitive_permissions":false}.

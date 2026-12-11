# Corpo Umano — Android/P5 source-only release blockers

Fonte `890b3345eef503bef360043c7442d537dd3c917e`, identità dichiarata `com.riccardopinato.edu_01`. Nessuna firma di produzione né collaudo fisico attribuiti.

- [ ] Il repository non contiene l'Android tree definitivo: workflow genera Flutter Android con applicationId dichiarato com.riccardopinato.edu_01; validare nel bundle finale.
- [ ] pubspec.yaml riporta version 0.32.0+32, README menziona 0.18: riconciliare marketing/release version prima di Play.
- [ ] Generatore Android: fissare targetSdk >=36, firma e immutabilità della release, non trarre status dal solo workflow debug APK.
- [ ] Verificare accuratezza contenuti scientifici, attribuzioni SVG/immagini e diritti commerciali, con revisore esperto dove serve.

- [ ] Produrre AAB singolo da sorgente fissata solo dopo approvazione, registrando SHA-256, certificato, target SDK, versionCode e merged manifest.
- [ ] Test fisici installazione/upgrade conservativo, privacy UI, permessi/revoca, storage e test Play Internal; evidenza legata all'esatto artifact.
- [ ] Privacy HTTPS, Data Safety, screenshot reali, app content, supporto e autorizzazione Play Console prima del rollout.

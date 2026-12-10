# Corpo Umano — matrice Data Safety (solo sorgente)

**SOURCE_ONLY_DATA_FLOW_INVENTORY / NOT APPROVED.** Esaminato `riccardopinato/App-corpo-umano@890b3345eef503bef360043c7442d537dd3c917e`. Non si tratta di dichiarazione Play o privacy policy approvata; nessun PASS.

| N. | Flusso o superficie da riconciliare |
|---|---|
| 1 | shared_preferences locale: verificare quali progressi o preferenze salvano i moduli e come possono essere cancellati/esportati. |
| 2 | Asset SVG e immagini anatomiche in assets/anatomy: provenienza/diritti e verifica di contenuto educativo; i file non provano assenza di SDK terzi. |
| 3 | Flutter Android scaffold viene generato da workflow: merged manifest e permessi non deducibili soltanto dal pubspec. |
| 4 | Contenuti anatomici potrebbero essere interpretati come informazioni sulla salute: verificare se dichiarazione Health apps è necessaria, senza fare claim terapeutici. |

Provenienza: `README.md`, `pubspec.yaml`, `lib/main.dart`, `lib/histology.dart`, `lib/games_v2.dart`, `release-kit/PLAY_PREPARATION.md`.

- [ ] Censire SDK transitivi, eventuali account/cloud, dati di utenti e minori se presenti, retention/export, backup e Google Play Data Safety sul bundle finale.
- [ ] Confermare posizione dei dati, flussi di rete reali, manifest unificato, autorizzazioni revocabili e cancellazione.
- [ ] Pubblicazione policy specifica HTTPS e accessibile in-app, questionari approvati dal titolare.

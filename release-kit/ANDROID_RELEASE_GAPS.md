# Corpo Umano — Android/P5 source-only release blockers

Fonte `890b3345eef503bef360043c7442d537dd3c917e`, identità dichiarata `com.riccardopinato.edu_01`. Nessuna firma di produzione né collaudo fisico attribuiti.

- [ ] Il repository non contiene l'Android tree definitivo: workflow genera Flutter Android con applicationId dichiarato com.riccardopinato.edu_01; validare nel bundle finale.
- [ ] pubspec.yaml e README riportano 0.32.0+32; identità documentale riconciliata, non certificazione del binario.
- [ ] Generatore Android: fissare targetSdk >=36, firma e immutabilità della release, non trarre status dal solo workflow debug APK.
- [ ] Verificare accuratezza contenuti scientifici, attribuzioni SVG/immagini e diritti commerciali, con revisore esperto dove serve.

- [ ] Produrre AAB singolo da sorgente fissata solo dopo approvazione, registrando SHA-256, certificato, target SDK, versionCode e merged manifest.
- [ ] Test fisici installazione/upgrade conservativo, privacy UI, permessi/revoca, storage e test Play Internal; evidenza legata all'esatto artifact.
- [ ] Privacy HTTPS, Data Safety, screenshot reali, app content, supporto e autorizzazione Play Console prima del rollout.


## Delta binario e provenienza immagini — 17/12/2026 (NO-GO)
- Sorgente `0ac2ef44bee1cf3b150c1e15590b37ff2640b8f2`; [CI esistente](https://github.com/riccardopinato/App-corpo-umano/actions/runs/49584841116), [AAB storico QA](https://github.com/riccardopinato/App-corpo-umano/actions/runs/49584841116/artifacts/16902631160). Archivio 52.020.587 B, SHA-256 `d7fe27f6b723820e352585a266178ed4277b2ecaba26ce3a8daaf7ed4fc1eabd`; AAB 52.199.435 B, SHA-256 `310efe0c76123c0dae39758e40e73fdea406c24e8929ad06994297c0f3f8f627`.
- Manifest AAB verificato: package `com.riccardopinato.edu_01`, 0.32.0/code 32, min API 24/target API 36. Unico permesso d'uso AndroidX interno, niente INTERNET nel manifest esaminato. Policy backup non specificata: valgono i default Android, nessuna prova di trasferimento o ripristino. DEX 856.316 B. Tutti i 12 ELF del bundle allineati almeno a 16 KiB; non è una prova degli split Play né di runtime. Firma JAR/digest verificati con cert **Android Debug** SHA-256 `8df7c696dc0fbb589a2bf1370d5504e6b00da55603f4cfee4b3c1f980eee5e2c`, non commerciale.
- Le cinque tavole nel bundle corrispondono per SHA-1 e dimensione alla revisione Commons indicata sotto. SHA-256 indipendenti in [anatomy-assets.sha256](anatomy-assets.sha256). La build interrompe il download se i byte cambiano; verificare i metadati e il diritto applicabile prima di aggiornare un hash.
  
| Tavola | Revisione file UTC | Metadato Commons |
| --- | --- | --- |
| [Organi](https://commons.wikimedia.org/wiki/File:Internal_organs.svg) | 2012-12-17T13:55:05Z | Pubblico dominio |
| [Scheletro](https://commons.wikimedia.org/wiki/File:Human_skeleton_%28svg_template%29.svg) | 2010-09-05T04:20:24Z | Pubblico dominio |
| [Muscoli](https://commons.wikimedia.org/wiki/File:Muscles_front_and_back.svg) | 2020-09-13T07:23:28Z | CC BY-SA 4.0 |
| [Nervi](https://commons.wikimedia.org/wiki/File:Nervous_system_diagram_unlabeled.svg) | 2016-02-23T16:06:57Z | CC BY-SA 4.0 |
| [Vasi](https://commons.wikimedia.org/wiki/File:Circulatory_System_it.svg) | 2021-07-14T21:51:52Z | Pubblico dominio |

Il Release Center mostra in locale crediti, fonte di ciascuna tavola e URL di licenza. Queste evidenze non variano lo stato dei gate e **non sono approvazioni legali, scientifiche o Play**. Prima della distribuzione: review dei diritti per il pubblico target, controllo anatomico da revisore qualificato, privacy HTTPS/in-app, Data Safety/Health apps secondo funzionalità reali, AAB e certificato commerciali, collaudo fisico. Le PR compilano e collaudano senza caricare i binari APK/AAB, pubblicando soltanto l’evidenza DEX non installabile.

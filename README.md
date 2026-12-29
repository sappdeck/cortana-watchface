# Cortana HUD — watchface Wear OS

Watchface in **Watch Face Format (WFF) v1** per Galaxy Watch 6 (Wear OS 4+, API 33+):
HUD tattico su nero OLED, figura olografica blu in alto, ora digitale grande al centro,
data ambra, due strumenti analogici in basso: frequenza cardiaca e batteria.

![Anteprima](docs/anteprima.jpg)

## Caratteristiche

- Ora digitale (formato 12/24 h sincronizzato col dispositivo), font military **Black Ops One** (OFL).
- Data in italiano secondo la lingua del Watch (giorno, numero, mese abbreviato).
- Strumento sinistro: **frequenza cardiaca istantanea** (bpm) con arco analogico
  (scala 40–180 bpm), sorgente WFF `[HEART_RATE]`.
- Strumento destro: **batteria %** con arco analogico, sorgente WFF `[BATTERY_PERCENT]`.
- Modalità ambient/always-on attenuata: sfondo e strumenti smorzati, ora leggibile.
- APK resource-only (`hasCode=false`), nessuna complicazione da assegnare: i dati
  arrivano direttamente dalle sorgenti WFF.

## Limite noto: FC a riposo

La frequenza cardiaca a riposo dell'ultima notte **non è mostrata**: la reference
ufficiale delle sorgenti WFF (`SourceType`) non espone alcun valore di riposo o
storico, e Samsung Health non lo rende disponibile ai quadranti WFF. Lo strumento
FC mostra quindi solo il valore istantaneo, senza dati inventati.

## Installazione (ADB sideload)

Prerequisiti: `adb` sul PC (Android platform-tools) e Watch sulla stessa rete Wi-Fi.

1. Sul Watch: **Impostazioni → Info orologio → Informazioni software** e tocca
   7 volte **Versione software** per attivare le opzioni sviluppatore.
2. **Impostazioni → Opzioni sviluppatore**: attiva **Debug ADB** e **Debug wireless**.
3. In **Debug wireless → Associa nuovo dispositivo** leggi indirizzo IP, porta e codice.
4. Sul PC:

   ```bash
   adb pair <IP>:<porta-associazione>   # inserisci il codice mostrato sul Watch
   adb connect <IP>:<porta-debug>
   adb install -r watchface-cortana.apk
   ```

5. Sul Watch tieni premuto sul quadrante attuale, scorri fino a **Cortana HUD** e selezionalo
   (in alternativa da app Galaxy Wearable sul telefono, sezione Quadranti).

Disinstallazione:

```bash
adb uninstall com.danielemilone.cortana.watchface
```

## Build da sorgenti

Requisiti: JDK 17+ e Android SDK con `build-tools;34.0.0` e `platforms;android-34`.

```bash
export JAVA_HOME=/path/al/jdk
export ANDROID_HOME=/path/all/android-sdk
./build.sh
```

Lo script compila le risorse con `aapt2`, allinea con `zipalign` e firma con un
keystore locale generato in `build/` (escluso da git insieme ad APK e password).
Risultato: `build/watchface-cortana.apk`.

Validazione XML con lo strumento ufficiale Google:

```bash
java -jar wff-validator.jar 1 app/src/main/res/raw/watchface.xml
```

## Struttura

```
app/src/main/
  AndroidManifest.xml          # hasCode=false, property WFF version 1
  res/raw/watchface.xml        # definizione WFF (canvas 450x450)
  res/xml/watch_face_info.xml  # metadati e anteprima
  res/drawable-nodpi/          # background.jpg (1024x1024), preview.png
  res/font/                    # Black Ops One (TTF + famiglia XML)
build.sh                       # build riproducibile aapt2/zipalign/apksigner
docs/anteprima.jpg             # anteprima con dati simulati
```

## Licenza e note

Codice sotto licenza MIT (vedi `LICENSE`). L'immagine di sfondo è stata generata
con Google Gemini ed è ispirata a Halo: materiale fan non ufficiale, non affiliato
a Microsoft o 343 Industries. Halo e Cortana sono marchi Microsoft.
Font Black Ops One sotto SIL Open Font License 1.1 (`docs/OFL-BlackOpsOne.txt`).

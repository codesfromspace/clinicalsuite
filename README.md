# Clinical Suite

Jedno lokální spouštěcí místo pro:

- Synapse
- PaperBrief
- Therapy Clock

Dashboard běží lokálně na:

```text
http://127.0.0.1:8220/
```

## Spuštění

Z Finderu:

- `ClinicalSuite.app` spustí všechny tři aplikace a otevře sjednocený dashboard.
- `StopClinicalSuite.app` ukončí dashboard i podřízené lokální servery.

Z terminálu:

```bash
./ClinicalSuite.command
./StopClinicalSuite.command
```

## Poznámky

Launcher nepřesouvá původní projekty. Používá je z jejich stávajících složek:

- `/Users/jakub.hajny/Documents/Codex/2026-04-28/obsah-1-dokumentace-2-v-pisy`
- `/Users/jakub.hajny/Documents/Codex/2026-04-26/paperbrief`
- `/Users/jakub.hajny/Documents/Codex/2026-04-29/vytvo-animaci-hodin-pro-ely-m`

Výchozí porty:

- Clinical Suite: `8220`
- Synapse: `3000`
- PaperBrief: `8000`
- Therapy Clock: `8123`

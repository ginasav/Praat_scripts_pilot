# Praat_scripts_pilot

Praat scripts for extracting segments of audio files based on [TextGrid](https://www.fon.hum.uva.nl/praat/manual/TextGrid.html) annotations. Developed as part of a PhD pilot study on speech data.

## Overview

These scripts automate the process of slicing longer audio recordings into smaller, meaningful chunks using annotation labels defined in Praat TextGrid files. This is useful for isolating specific words, phrases, or labelled intervals for further phonetic or linguistic analysis.

## Scripts

| Script | Description |
|--------|-------------|
| `extract_frase_parola.praat` | Extracts audio segments corresponding to annotated phrases and words (*frase* / *parola*) from a TextGrid |
| `extract_label_1 (1).praat` | Extracts audio segments matching a specific label from a TextGrid tier |

## Getting Started

### Prerequisites

- [Praat](https://www.fon.hum.uva.nl/praat/) (version 6.0 or later recommended)
- Audio files (`.wav`) with corresponding TextGrid annotation files (`.TextGrid`)

### Usage

1. Open **Praat**.
2. Load your audio file and its associated TextGrid.
3. Open the desired script via **Praat > Open Praat script…**
4. Adjust any parameters (e.g. tier number, output directory) as needed.
5. Run the script — extracted audio segments will be saved to the specified output folder.

## Workflow

```
Audio file (.wav)  +  TextGrid (.TextGrid)
                 │
                 ▼
         Praat script
                 │
                 ▼
   Extracted audio segments (.wav)
   (one file per annotated interval)
```

## License

This project is part of an academic PhD research effort. Please contact the author for usage permissions.

## Author

[ginasav](https://github.com/ginasav)

# ZonXhader

An SDR ReShade preset for [ZonX](https://github.com/zounio/ZonX). Bring out the blue in the water, the edges of palm leaves and the lights along the coast after dark. Adjust the whole look with **Overall mix**, or tune the sky, shadows and fine detail separately.

**[Compare 10 scenes in your browser](https://zounio.github.io/ZonXhader/)** · **[Installation](#installation)** · **[Download the preset and effect](https://github.com/zounio/ZonXhader/raw/refs/heads/main/docs/ZonXhader.zip)**

[![Poolside with ReShade off on the left and ZonXhader on the right](docs/preview.jpg)](https://zounio.github.io/ZonXhader/)

## Installation

### What you need

| Download | What to get |
| --- | --- |
| [ZonX for Windows x64](https://github.com/zounio/ZonX/releases) | A working installation with your own game files. Use SDR output. |
| [ReShade](https://reshade.me/#download) | The standard Windows installer. The screenshots use ZonX 1.2.4 and ReShade 6.9.0. |
| [ZonXhader.zip](https://github.com/zounio/ZonXhader/raw/refs/heads/main/docs/ZonXhader.zip) | Only the custom `.fx` effect and its `.ini` preset. |

No extra shader packs, textures, depth access or add-ons are required. The ZIP contains no game files, ReShade runtime, ZonX binaries or OptiScaler files.

### 1. Set up ReShade

Launch ZonX once to check that it works, then close it. Back up any existing settings. If the ReShade overlay already opens in ZonX, go straight to step 2.

- **Clean installation.** Run the ReShade installer. Browse to **`bin\ZonX.exe`** inside your ZonX folder. The launcher in the parent folder is a separate application. Choose **DirectX 10/11/12** and skip optional effect packs.
- **Already have a `dxgi.dll`?** Keep it in place. If it belongs to OptiScaler, follow the instructions below. For other loaders, check their compatibility instructions before installing.

<details>
<summary>Using OptiScaler alongside ReShade</summary>

[OptiScaler](https://github.com/optiscaler/OptiScaler/releases) is optional. If you already use it as `dxgi.dll`, let it load ReShade.

1. Open the official ReShade setup EXE as an archive with [7-Zip](https://www.7-zip.org/). Extract only `ReShade64.dll` next to `ZonX.exe` and OptiScaler's `dxgi.dll`.
2. In [OptiScaler.ini](https://github.com/optiscaler/OptiScaler/blob/master/OptiScaler.ini), find `[Plugins]` and set `LoadReshade = true`. Keep your other settings.
3. Launch ZonX and look for the ReShade startup banner. Use only one ReShade loader.

</details>

### 2. Copy the two files

Extract the contents of **ZonXhader.zip** into the folder containing `ZonX.exe`. Merge the `reshade-shaders` folder if it already exists. If you downloaded the whole repository, copy the contents of [preset](preset/) instead.

```text
bin\
├── ZonX.exe
├── ZonXhader.ini
└── reshade-shaders\
    └── Shaders\
        └── ZonXhader.fx
```

### 3. Turn on ZonXhader

Start ZonX and press **Home** to open ReShade. Choose **ZonXhader.ini** in the preset picker. Check **ZonXhader** in the effects list. Toggle that checkbox to compare the result in your own scene.

### Adjust the look

- Lower **Overall mix** for a subtler result.
- Reduce **Fine detail** or **Local contrast** if your upscaler already sharpens the image.
- Adjust **Sky blue**, **Coastal water** or **Backlit shadows** for specific lighting. The shader works on the whole frame, so similar colors in the HUD can change too.

### Troubleshooting and removal

- **No overlay** — Check for the ReShade banner on startup. Confirm you installed beside the running `ZonX.exe` and check your overlay hotkey.
- **Missing effect** — Add `.\reshade-shaders\Shaders` to **Settings → Effect search paths** in ReShade. Return to **Home → Reload** and select the preset again.
- **Unexpected colors** — Check that SDR is active and disable other color grading effects while comparing.
- **Remove ZonXhader** — Switch to your previous preset, exit ZonX and remove only `ZonXhader.ini` and `ZonXhader.fx`. Leave shared ReShade and OptiScaler files in place.

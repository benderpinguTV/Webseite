# Roblox-Projekt mit Rojo

Dieses Repo enthält den Quellcode für das Roblox-Spiel als normale `.lua`-Dateien.
[Rojo](https://rojo.space) synct diese Dateien live nach Roblox Studio — damit funktionieren
Git-Versionierung, Code-Editoren und Claude Code ganz normal auf dem Projektordner.

## Projektstruktur

```
default.project.json      Rojo-Konfiguration: welcher Ordner landet wo in Studio
rokit.toml                Toolchain-Pinning (Rojo-Version)
src/
  server/                 → ServerScriptService.Server
    Main.server.lua       Server-Einstiegspunkt (Script)
    DataManager.lua       Spielerdaten laden/speichern (ModuleScript)
  shared/                 → ReplicatedStorage.Shared
    GameConfig.lua        Zentrale Spieleinstellungen (ModuleScript)
  client/                 → StarterPlayer.StarterPlayerScripts.Client
    Main.client.lua       Client-Einstiegspunkt (LocalScript)
```

**Namenskonvention:** `Name.server.lua` → Script, `Name.client.lua` → LocalScript,
`Name.lua` → ModuleScript.

## Einrichtung (einmalig)

### 1. Rojo installieren (Linux)

Eine der drei Varianten:

```sh
# Variante A: über Rokit (empfohlen, nutzt rokit.toml)
curl -fsSL https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash
rokit install

# Variante B: über Cargo
cargo install rojo

# Variante C: fertiges Binary
# https://github.com/rojo-rbx/rojo/releases → rojo-*-linux-x86_64.zip entpacken,
# nach ~/.local/bin/ legen und ausführbar machen
```

Prüfen: `rojo --version`

### 2. Rojo-Plugin in Studio installieren

- Entweder aus dem Creator Store: „Rojo" von *boatbomber/rojo-rbx* suchen und installieren
- Oder per Kommandozeile: `rojo plugin install` (installiert das Plugin automatisch,
  wenn Studio auf demselben Rechner läuft)

### 3. Bestehende Scripts übernehmen

Falls du in Studio schon eigene Versionen von `DataManager`, `Main` oder `GameConfig` hast:
Code in Studio öffnen, kopieren und in die entsprechende Datei unter `src/` einfügen.
Die Dateien hier sind lauffähige Startversionen — überschreib sie einfach mit deinem Stand.

## Täglicher Workflow

```sh
rojo serve
```

Dann in Roblox Studio: Rojo-Plugin öffnen → **Connect** (Standard: `localhost:34872`).
Ab jetzt landet jede Änderung an den Dateien in `src/` sofort in Studio.

1. Dateien in `src/` bearbeiten (Editor oder Claude Code)
2. In Studio zuschauen, wie die Änderungen reinsyncen
3. **Play** drücken zum Testen
4. Committen: `git add -A && git commit -m "..."`

## Einmalig eine Place-Datei bauen (optional)

Ohne Live-Sync, z. B. für CI oder einen sauberen Neustart:

```sh
rojo build -o game.rbxlx
```

Die Datei dann in Studio öffnen. (`*.rbxlx` ist in `.gitignore` — Build-Artefakte
gehören nicht ins Repo.)

## Wichtig

- **Quelle der Wahrheit ist dieses Repo**, nicht Studio. Änderungen direkt in Studio
  an gesyncten Scripts werden beim nächsten Sync überschrieben — Code immer in den
  Dateien unter `src/` ändern.
- Nicht-Code-Inhalte (Maps, Models, Terrain) bleiben in Studio und werden dort gespeichert;
  Rojo verwaltet in diesem Setup nur die Script-Ordner.

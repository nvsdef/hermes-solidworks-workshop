# Hermes + SolidWorks Workshop Kit

Clone or copy this folder onto each laptop, then run in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

Options:
- `-Instructor`: also installs the example design standards.
- `-Profile <name>`: installs into a Hermes profile, e.g. `-Profile solidworks-workshop` for the desktop app.
- `-ModelUrl http://<ip>:8000`: checks that the model server answers.

The script installs SolidPilot to `C:\SolidPilot` but doesn't connect it. Attendees connect it themselves in class (`CONNECT_SOLIDWORKS.md`). SolidPilot's execution server has to be compiled once: build it on a machine with Visual Studio 2022, then put the contents of its `bin\Debug` folder in `solidpilot-bin\` here. Laptops then get the pre-built copy.

## What setup.ps1 does
- Checks for SolidWorks 2026 (it does not install it, because it's licensed software).
- Installs Hermes with the official Windows installer, which also provides Git and Python.
- Creates `C:\SW` with `AGENTS.md` and `handouts\`.
- Installs `SOUL.md` and the `solidworks-part-builder` skill into `%LOCALAPPDATA%\hermes`.
- Checks that the model on the GB10 answers.

## Then, once per laptop
1. Open a new PowerShell window.
2. Run `hermes setup` and point it at the GB10: `http://<GB10-IP>:8000/v1`.
3. Run `hermes tools` and turn off the terminal tool.
4. Open SolidWorks once and set the default part template to MMGS (millimetres).

## Folder layout
| Path | What it is |
|---|---|
| `setup.ps1` | The installer |
| `hermes/SOUL.md`, `hermes/AGENTS.md` | Agent identity and project facts |
| `skills/solidworks-part-builder/` | The skill installed on every laptop |
| `exercise/` | Handouts: skill template, example standards, add-on prompts |
| `CONNECT_SOLIDWORKS.md` | The step attendees do in class |

Before the workshop, fill in SolidPilot's launch command in `CONNECT_SOLIDWORKS.md`. It comes from SolidPilot's own install instructions.

# Build

AI may only run the Debug compile below, to check that code changes build. Nothing else.

## Verify a change compiles

Run from the repo root:

```bat
cmd.exe /C "CALL "C:\Program Files (x86)\Embarcadero\Studio\22.0\bin\rsvars.bat" && MSBUILD "KaM_Remake.dproj" /p:Config=Debug /p:Platform=Win32 /t:Build /clp:ErrorsOnly /fl"
```

- Delphi 11 (Studio 22.0). Use the `rsvars.bat` of whichever installed version, e.g. `23.0`, `37.0`.
- Full log: `msbuild.log`. Intermediate `.dcu` in `dcu/`.

## Gotchas

- `bat/` scripts are legacy, do not use them.
- `KaM_Remake.cfg` / `KaM_Remake.dof` are dead Delphi 7 leftovers, ignored by MSBuild.
- `{$WARN ... ERROR}` in `KaM_Remake.inc` promotes many warnings to errors on purpose - fix the warning, do not silence it.

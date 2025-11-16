ULTJBSharp Full Patched Release
=================================

This archive contains:
  - src/   -> all patched C# source projects
  - build_ULTJBSharp.ps1 -> helper script to build and stage plugins
  - output/ (created after running the script)

How to use
----------

1. Extract this ZIP somewhere on your Windows dev machine, e.g.:

   D:\ULTJBSharp_Dev\ULTJBSharp_Release\

   You should see:

   - D:\ULTJBSharp_Dev\ULTJBSharp_Release\src\...
   - D:\ULTJBSharp_Dev\ULTJBSharp_Release\build_ULTJBSharp.ps1

2. Open PowerShell and run (optionally as Administrator):

   cd D:\ULTJBSharp_Dev\ULTJBSharp_Release
   .\build_ULTJBSharp.ps1

   Or to just simulate:

   .\build_ULTJBSharp.ps1 -Simulate

3. On success, your built plugin DLLs and JSON manifests will be
   placed in:

   .\output\addons\counterstrikesharp\plugins\UltimateJailbreak\

4. Upload everything inside that `addons` folder directly to your
   CS2 server under:

   game/csgo/addons/counterstrikesharp/plugins/UltimateJailbreak/

5. Restart the server, then in the CS2 console run:

   css_plugins list

   You should see ULTJBSharp.* plugins loaded without errors.

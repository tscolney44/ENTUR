# ENTUR

## Push from a phone
1. On GitHub open the repository, then Code > Codespaces > Create codespace.
2. Drag or upload entur.zip into the file list.
3. In the terminal run:

       unzip -o entur.zip && rm entur.zip
       git add -A && git commit -m "ENTUR part 1" && git push

## Build a release
GitHub > Actions > Release > Run workflow > enter a version.

## Notes
- The APK uses a temporary debug key that changes every build, so uninstall the old app before installing a new one. A permanent signing key is needed before public release.
- The IPA is unsigned and cannot be installed without signing.

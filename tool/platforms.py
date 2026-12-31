# Adds internet permission and the sign-in link to the generated platform files.
import pathlib, plistlib

m = pathlib.Path('android/app/src/main/AndroidManifest.xml')
s = m.read_text()
if 'login-callback' not in s:
    s = s.replace('<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
    s = s.replace('android:label="entur"', 'android:label="ENTUR"')
    link = '''<intent-filter>
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data android:scheme="entur" android:host="login-callback"/>
            </intent-filter>
        </activity>'''
    s = s.replace('</activity>', link, 1)
    m.write_text(s)

s = m.read_text()
if 'LEANBACK' not in s:
    s = s.replace('<application', '<uses-feature android:name="android.software.leanback" android:required="false"/>\n    <uses-feature android:name="android.hardware.touchscreen" android:required="false"/>\n    <application android:banner="@drawable/banner"', 1)
    s = s.replace('android.intent.category.LAUNCHER"/>', 'android.intent.category.LAUNCHER"/>\n                <category android:name="android.intent.category.LEANBACK_LAUNCHER"/>')
    m.write_text(s)
pathlib.Path('android/app/src/main/res/drawable/banner.png').write_bytes(pathlib.Path('assets/banner.png').read_bytes())
for f in pathlib.Path('android/app/src/main/res').glob('drawable*/launch_background.xml'):
    f.write_text(f.read_text().replace('@android:color/white', '@android:color/black').replace('?android:colorBackground', '@android:color/black'))
i = pathlib.Path('web/index.html')
i.write_text(i.read_text().replace('<title>entur</title>', '<title>ENTUR</title>'))

p = pathlib.Path('ios/Runner/Info.plist')
d = plistlib.loads(p.read_bytes())
d['CFBundleDisplayName'] = 'ENTUR'
d['CFBundleURLTypes'] = [{'CFBundleURLSchemes': ['entur']}]
d['NSPhotoLibraryUsageDescription'] = 'Choose a thumbnail'
p.write_bytes(plistlib.dumps(d))

# Android lint crashes inside a plugin during release builds, so skip that check.
for name, q in (('android/build.gradle.kts', '"'), ('android/build.gradle', "'")):
    g = pathlib.Path(name)
    if g.exists() and 'lintVital' not in g.read_text():
        g.write_text(g.read_text() + '\nsubprojects {\n    tasks.matching { it.name.startsWith(' + q + 'lintVital' + q + ') }.configureEach { enabled = false }\n}\n')

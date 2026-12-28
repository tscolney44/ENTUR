# Adds internet permission and the sign-in link to the generated platform files.
import pathlib, plistlib, re

m = pathlib.Path('android/app/src/main/AndroidManifest.xml')
if m.exists():
    s = m.read_text()
    if 'login-callback' not in s:
        s = s.replace('<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
        s = re.sub(r'android:label="[^"]*"', 'android:label="ENTUR"', s, count=1)
        link = '''<intent-filter>
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data android:scheme="entur" android:host="login-callback"/>
            </intent-filter>
        </activity>'''
        s = s.replace('</activity>', link, 1)
        m.write_text(s)

p = pathlib.Path('ios/Runner/Info.plist')
if p.exists():
    d = plistlib.loads(p.read_bytes())
    d['CFBundleDisplayName'] = 'ENTUR'
    d['CFBundleURLTypes'] = [{'CFBundleURLSchemes': ['entur']}]
    p.write_bytes(plistlib.dumps(d))

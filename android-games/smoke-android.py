import re
import subprocess
import time
import xml.etree.ElementTree as ET

PACKAGE = 'vn.edu.pks.minigames'
DEVICE_XML = '/sdcard/pks-ui.xml'

def adb(*args):
    return subprocess.check_output(('adb', *args), text=True, timeout=30)

def node_with(label):
    for _ in range(8):
        try:
            adb('shell', 'uiautomator', 'dump', DEVICE_XML)
            tree = ET.fromstring(adb('shell', 'cat', DEVICE_XML).strip())
            for node in tree.iter('node'):
                fields = (node.get('text', ''), node.get('content-desc', ''))
                if any(label in field for field in fields):
                    return node
        except (subprocess.CalledProcessError, ET.ParseError):
            pass
        time.sleep(1)
    raise AssertionError('Screen text missing: ' + label)

def tap(label):
    bounds = node_with(label).get('bounds', '')
    x1, y1, x2, y2 = map(int, re.findall(r'\d+', bounds))
    adb('shell', 'input', 'tap', str((x1+x2)//2), str((y1+y2)//2))

adb('install', '-r', 'android-games/app/build/outputs/apk/debug/app-debug.apk')
adb('shell', 'am', 'start', '-W', '-n', f'{PACKAGE}/.MainActivity')
for card, content in (
    ('Chuyến bay qua bản', 'Cất cánh'),
    ('Đường truyền bản làng', 'Làm lại'),
    ('Thử thách Tin học', 'Bàn phím'),
):
    tap(card)
    node_with(content)
    if card == 'Chuyến bay qua bản':
        adb('shell', 'input', 'keyevent', 'KEYCODE_BACK')
    else:
        tap('Kho game')
    node_with('Chọn trò chơi')
    print('Passed open and back:', card, flush=True)

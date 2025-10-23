from PIL import Image
import os

root = os.path.join(os.getcwd(), 'assets')
if not os.path.isdir(root):
    print('NO_ASSETS_FOLDER')
    exit(1)

bad = []
for dirpath, dirs, files in os.walk(root):
    for f in files:
        if f.lower().endswith(('.png', '.jpg', '.jpeg', '.webp')):
            path = os.path.join(dirpath, f)
            try:
                with Image.open(path) as img:
                    img.verify()
                print(f'OK: {os.path.relpath(path)}')
            except Exception as e:
                print(f'BAD: {os.path.relpath(path)} -> {e}')
                bad.append(path)

if bad:
    print('\nSUMMARY: {} bad files'.format(len(bad)))
else:
    print('\nSUMMARY: all images OK')

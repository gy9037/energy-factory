"""Resolve an archived R/P path into this collaboration checkout."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
COLLAB = Path(__file__).resolve().parent

def resolve(value):
    value = value.replace('\\', '/')
    if '/reactor-idle/' in value:
        value = value.split('/reactor-idle/', 1)[1]
    if value.startswith('R/'):
        value = value[2:]
    for prefix in ('P/', 'product/energy-factory-art-p2-r2/'):
        if value.startswith(prefix): return ROOT / value[len(prefix):]
    if value.startswith(('research/', 'tasks/', 'decisions/', 'plans/', 'logs/')):
        return COLLAB / value
    return ROOT / value

if __name__ == '__main__':
    for value in sys.argv[1:]:
        path = resolve(value)
        print(path)
        if not path.exists(): print('MISSING: excluded historical item or unresolved path', file=sys.stderr)

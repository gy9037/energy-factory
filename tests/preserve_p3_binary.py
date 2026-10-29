"""Create a dedicated P3 archive without changing the running recorder's target."""
import hashlib, json, pathlib, shutil
root=pathlib.Path(__file__).resolve().parents[1]
source=root/'builds/macos/p3/Energy Factory P3.app'
target=root/'builds/macos/p3-fixed-633812f/Energy Factory P3.app'
expected='59b97fe7e57fff57e4822984c266b1eeb22a220cbe18db8e6ca05a77365e3e2f'
relative=pathlib.Path('Contents/MacOS/Energy Factory P3')
assert hashlib.sha256((source/relative).read_bytes()).hexdigest()==expected
if not target.exists():shutil.copytree(source,target)
assert hashlib.sha256((target/relative).read_bytes()).hexdigest()==expected
record={'archive':str(target),'recorderTarget':str(source),'sha256':expected,
        'note':'Running recorder already holds original argv. Both original and archive remain frozen; P4 exports only to p4.'}
(root/'docs/verification/evidence/p3/fixed-binary-preservation.json').write_text(json.dumps(record,indent=2))
print(json.dumps(record))

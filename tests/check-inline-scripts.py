from html.parser import HTMLParser
from pathlib import Path
import subprocess
import tempfile

class InlineScripts(HTMLParser):
    def __init__(self):
        super().__init__()
        self.scripts = []
        self.capture = False
        self.current = []

    def handle_starttag(self, tag, attrs):
        if tag.lower() == "script":
            self.capture = True
            self.current = []

    def handle_data(self, data):
        if self.capture:
            self.current.append(data)

    def handle_endtag(self, tag):
        if tag.lower() == "script" and self.capture:
            self.scripts.append("".join(self.current))
            self.capture = False

html = Path("index.html").read_text(encoding="utf-8")
parser = InlineScripts()
parser.feed(html)
scripts = [code for code in parser.scripts if code.strip()]
if not scripts:
    raise SystemExit("No inline JavaScript found in index.html")

with tempfile.TemporaryDirectory() as directory:
    for index, code in enumerate(scripts, start=1):
        path = Path(directory) / f"inline-{index}.mjs"
        path.write_text(code, encoding="utf-8")
        result = subprocess.run(["node", "--check", str(path)], text=True)
        if result.returncode:
            raise SystemExit(f"Inline script {index} has a JavaScript syntax error")

print(f"PASS: {len(scripts)} inline script(s) passed Node.js syntax validation.")

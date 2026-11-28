"""Run a lab program for real and save terminal screenshots of the session.

The program runs in a pseudo terminal (pexpect), so the screenshot shows exactly
what you would see when typing the inputs yourself: prompts, typed input, output.

Usage:
  capture.py c   <binary> <scenario.txt> <out_dir>
      scenario.txt: blocks separated by a line "## <shot name>"; each block is one fresh
      run of the program, one input per line. One PNG per block.
  capture.py sql <file.sql> <out_dir> [mysql args...]
      file.sql: sections start with a line "-- @shot <name>". All sections run in one
      mysql session (state carries over). One PNG per section. Lines before the first
      marker run silently (setup).
"""
import re
import sys
from pathlib import Path

import pexpect
from PIL import Image, ImageDraw, ImageFont

ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]|\x1b[=>]|\x07")
FONT = ImageFont.truetype("/System/Library/Fonts/Menlo.ttc", 26)
BOLD = ImageFont.truetype("/System/Library/Fonts/Menlo.ttc", 26, index=1)


def clean(text):
    text = ANSI.sub("", text).replace("\r\n", "\n").replace("\r", "")
    return text.expandtabs(8)


def render(text, title, out_png):
    """Draw text in a macOS style dark terminal window."""
    lines = []
    for line in text.rstrip("\n").split("\n"):   # wrap like a 120 column terminal
        lines += [line[i:i + 120] for i in range(0, max(len(line), 1), 120)]
    cw = FONT.getbbox("M")[2]
    lh = 34
    pad, bar = 28, 56
    width = max(80, max(len(l) for l in lines) + 1) * cw + 2 * pad
    height = bar + pad + lh * len(lines) + pad
    img = Image.new("RGB", (width, height), (30, 30, 32))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, width, bar], fill=(52, 52, 56))
    for i, col in enumerate([(255, 95, 87), (254, 188, 46), (40, 200, 64)]):
        x = 28 + i * 36
        d.ellipse([x, 18, x + 20, 38], fill=col)
    tw = BOLD.getbbox(title)[2]
    d.text(((width - tw) / 2, 14), title, font=BOLD, fill=(200, 200, 204))
    y = bar + pad
    for line in lines:
        d.text((pad, y), line, font=FONT, fill=(232, 232, 232))
        y += lh
    img.save(out_png)
    print("wrote", out_png)


def run_c(binary, scenario, out_dir):
    blocks = re.split(r"^## (.+)$", Path(scenario).read_text(), flags=re.M)[1:]
    name_base = Path(binary).name
    for i in range(0, len(blocks), 2):
        shot, inputs = blocks[i].strip(), blocks[i + 1].strip().splitlines()
        child = pexpect.spawn(binary, encoding="utf-8", env={"TERM": "dumb", "LANG": "en_US.UTF-8", "LC_ALL": "en_US.UTF-8"}, timeout=5)
        log = []
        child.logfile_read = _Collector(log)
        for value in inputs:
            child.expect(r": $")
            child.sendline(value)
        child.expect(pexpect.EOF)
        text = f"$ ./{name_base}\n" + clean("".join(log))
        Path(out_dir, f"{shot}.txt").write_text(text)
        render(text, f"Terminal - ./{name_base}", Path(out_dir, f"{shot}.png"))


def run_sql(sql_file, out_dir, mysql_args):
    sections = re.split(r"^-- @shot (.+)$", Path(sql_file).read_text(), flags=re.M)
    child = pexpect.spawn("mysql", mysql_args, encoding="utf-8",
                          env={"TERM": "dumb", "LANG": "en_US.UTF-8", "LC_ALL": "en_US.UTF-8", "PATH": "/opt/homebrew/bin:/usr/bin:/bin"},
                          timeout=10)
    prompt = r"mysql> $"
    child.expect(prompt)
    log = []
    child.logfile_read = _Collector(log)

    def statements(block):
        # drop comment-only lines, split where a line ends with the current delimiter;
        # "DELIMITER //" lines are sent on their own and change the delimiter (triggers)
        delim, buf = ";", []
        for line in block.splitlines():
            if line.strip().startswith("--") or (not buf and not line.strip()):
                continue
            if not buf and line.strip().upper().startswith("DELIMITER"):
                delim = line.split()[1]
                yield line.strip()
                continue
            buf.append(line.rstrip())
            if line.rstrip().endswith(delim):
                yield "\n".join(buf).strip()
                buf = []
        if buf:
            yield "\n".join(buf).strip()

    def send(stmt):
        lines = stmt.splitlines()
        for j, line in enumerate(lines):
            child.sendline(line)
            if j < len(lines) - 1:
                child.expect(r"-> $")
        child.expect(prompt)

    for stmt in statements(sections[0]):          # setup, not shown
        send(stmt)
    for i in range(1, len(sections), 2):
        shot = sections[i].strip()
        log.clear()
        log.append("mysql> ")
        for stmt in statements(sections[i + 1]):
            send(stmt)
        text = clean("".join(log))
        text = re.sub(r"\n?mysql>\s*$", "", text)
        Path(out_dir, f"{shot}.txt").write_text(text)
        title = " ".join(["mysql"] + [a for a in mysql_args if not a.startswith("-p")])
        render(text, f"Terminal - {title}", Path(out_dir, f"{shot}.png"))
    child.sendline("exit")
    child.expect(pexpect.EOF)


class _Collector:
    def __init__(self, sink):
        self.sink = sink

    def write(self, s):
        self.sink.append(s)

    def flush(self):
        pass


if __name__ == "__main__":
    mode = sys.argv[1]
    Path(sys.argv[4 if mode == "c" else 3]).mkdir(exist_ok=True)
    if mode == "c":
        run_c(sys.argv[2], sys.argv[3], sys.argv[4])
    elif mode == "sql":
        run_sql(sys.argv[2], sys.argv[3], sys.argv[4:])
    else:
        sys.exit(__doc__)

"""Compares the Windows program with the Python version of the same tool."""
import os
import subprocess
import sys

EXE = os.path.abspath(sys.argv[1])
SAME = ['110 Nm lbf.ft', '8 bar', '3/8 in mm', '1-3/8 in mm', '--list', '--fraction 13', '--fraction 38,1 --denominator 16', '2 t', '12,5 cfm', '0.001 mm', '500 kW']
WRONG = ['1', '1 furlong', '1 Nm bar', '3/0 in']


def run(command):
    r = subprocess.run(command, capture_output=True, text=True, encoding="utf-8")
    return r.returncode, r.stdout


for line in SAME:
    ours = run([EXE, *line.split()])
    python = run([sys.executable, "-m", "workshop_units.cli", *line.split()])
    assert ours == python and ours[0] == 0, (line, ours, python)
for line in WRONG:
    ours = run([EXE, *line.split()])
    assert ours == (2, ""), (line, ours)
assert run([EXE, "--version"]) == (0, "1.0.0\n")
assert "usage:" in run([EXE, "--help"])[1]
print(len(SAME) + len(WRONG) + 2, "checks passed")

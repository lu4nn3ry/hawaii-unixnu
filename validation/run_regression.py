#!/usr/bin/env python3
"""Roda todas as gates e escreve um resumo de regressao local."""
import datetime
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
RESULTS = HERE / "results"
STEPS = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
         20)


def main():
    rows = []
    for step in STEPS:
        proc = subprocess.run([sys.executable, str(HERE / "validate.py"), str(step)],
                              capture_output=True, text=True, timeout=600)
        path = RESULTS / f"step{step}.json"
        try:
            data = json.loads(path.read_text())
            status = data["status"]
            failed = data.get("failed") or []
            detail = proc.stdout.strip().splitlines()[-1] if proc.stdout.strip() else ""
        except Exception as exc:
            status, failed, detail = "ERROR", [str(exc)], proc.stderr.strip()[:200]
        rows.append((step, status, failed, detail))

    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    out = HERE / f"REGRESSION-{stamp}.md"
    lines = [f"# Regressao das gates — {stamp}", "",
             "| Gate | Status | Falhas | Detalhe |", "|---|---|---|---|"]
    for step, status, failed, detail in rows:
        lines.append(f"| {step} | {status} | {', '.join(failed) or '-'} | {detail[:120]} |")
    lines += ["", "Resultados brutos: `validation/results/stepN.json`.", ""]
    out.write_text("\n".join(lines))
    print(out)
    for step, status, failed, _ in rows:
        print(f"gate {step}: {status} {failed}")


if __name__ == "__main__":
    main()

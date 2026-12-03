#!/usr/bin/env python3
"""Cut one drill out of a raw watch log into an anonymised trace fixture (docs/TESTING.md section 2).

    scripts/cut_trace.py ptp-watch-1764770000.diagnostics.csv --start 14:02:10 --end 14:02:55 \
        --mark 14:02:31 -o Packages/PTPCore/Tests/Fixtures/table-walk-away.csv

--start is when the watch was armed: t_ms in the fixture counts from it, so no wall-clock time is kept.
--end is the last moment to keep. For a signal-loss drill, end at the last reading before the silence.
--mark (optional) is the moment of separation from the results sheet; the script prints its offset for the
expectation in TraceReplayTests.swift.
Times are local clock times (HH:MM:SS) on the log's own date, or Unix milliseconds.
The raw log never goes into the repo; only the fixture does.
"""
import argparse
import csv
import sys
from datetime import datetime
from pathlib import Path

HEADER = ["t_ms", "distance_m", "source", "app_state", "battery_pct", "rssi_dbm"]


def to_ms(value: str, day: datetime) -> int:
    if value.isdigit():
        return int(value)
    clock = datetime.strptime(value, "%H:%M:%S").time()
    return int(datetime.combine(day.date(), clock).timestamp() * 1000)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("raw", type=Path)
    parser.add_argument("--start", required=True)
    parser.add_argument("--end", required=True)
    parser.add_argument("--mark")
    parser.add_argument("-o", "--output", required=True, type=Path)
    args = parser.parse_args()

    if "ptp-phone" in args.raw.name:
        sys.exit("that is a phone log: traces come from the watch log (ptp-watch-...), which the alarm runs on")
    if args.output.name.endswith(".diagnostics.csv"):
        sys.exit("name the fixture after the drill, e.g. table-walk-away.csv, not .diagnostics.csv")

    with args.raw.open(newline="") as f:
        reader = csv.reader(f)
        header = next(reader, None)
        if header is None or header[:5] != HEADER[:5]:
            sys.exit(f"not a PTP reading log: header is {header}")
        rows = [row + [""] * (len(HEADER) - len(row)) for row in reader if row]
    if not rows:
        sys.exit("the log has no readings")

    day = datetime.fromtimestamp(int(rows[0][0]) / 1000)
    start, end = to_ms(args.start, day), to_ms(args.end, day)
    if end <= start:
        sys.exit("--end must come after --start")
    kept = [[str(int(row[0]) - start)] + row[1:len(HEADER)] for row in rows if start <= int(row[0]) <= end]
    if not kept:
        sys.exit("no readings between --start and --end: check the times and the log's date")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(HEADER)
        writer.writerows(kept)

    print(f"{args.output}: {len(kept)} readings over {(end - start) / 1000:.1f} s")
    if args.mark:
        print(f"separation at .milliseconds({to_ms(args.mark, day) - start})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

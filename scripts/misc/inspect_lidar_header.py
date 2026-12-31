"""Inspect LAS/LAZ metadata without reading or decompressing point records."""
import argparse
from contextlib import redirect_stdout
from pathlib import Path
import laspy

DEFAULT_DIRECTORY = "./data/raw_lidar"  # Change to your LiDAR folder if desired.


def inspect_header(file_path):
    with laspy.open(file_path, mode="r") as reader:
        h = reader.header
        print("=== FILE METADATA ===")
        print("File:", file_path)
        print("Size (MiB):", f"{file_path.stat().st_size / 2**20:.2f}")
        print("LAS version:", h.version)
        print("Point format:", h.point_format.id)
        print("Point count:", f"{h.point_count:,}")
        print("Creation date:", h.creation_date)
        print("Generating software:", h.generating_software)
        print("System identifier:", h.system_identifier)
        print("Dimensions:", ", ".join(h.point_format.dimension_names))

        print("\n=== COORDINATE BOUNDS AND STORAGE ===")
        for i, axis in enumerate("XYZ"):
            print(f"{axis}:")
            print(f"  Minimum: {h.mins[i]:.12f}")
            print(f"  Maximum: {h.maxs[i]:.12f}")
            print(f"  Extent:  {h.maxs[i] - h.mins[i]:.12f}")
            print(f"  Scale:   {h.scales[i]:.12g}")
            print(f"  Offset:  {h.offsets[i]:.12g}")
        print("Coordinate formula: coordinate = stored integer * scale + offset")

        print("\n=== COORDINATE REFERENCE SYSTEM (CRS) ===")
        try:
            crs = h.parse_crs()
        except Exception as exc:
            print("Could not parse CRS:", exc)
            crs = None

        if crs is None:
            print("No readable embedded CRS. Check the original USGS metadata.")
        else:
            print("Name:", crs.name)
            print("Authority:", crs.to_authority())
            print("Coordinate axes and units:")
            for axis in crs.axis_info:
                print(f"  {axis.name} ({axis.direction}): {axis.unit_name}"
                      f" [SI conversion factor: {axis.unit_conversion_factor}]")
            for sub in crs.sub_crs_list:
                print("Component CRS:", sub.name, sub.to_authority())
            print("Full CRS WKT:")
            print(crs.to_wkt(pretty=True))
            if len(crs.axis_info) < 3:
                print("Vertical CRS/units not established by these axes; "
                      "check USGS metadata before assuming Z units.")

        print("\n=== VARIABLE LENGTH RECORDS (VLR / EVLR) ===")
        for label, records in (("VLR", h.vlrs), ("EVLR", h.evlrs or [])):
            for rec in records:
                print(f"{label}: user={rec.user_id!r}, id={rec.record_id}, "
                      f"description={rec.description!r}")
        print("\nNote: header bounds cover all points, not ground class 2 only.")
        print("Point classifications and actual nominal tile edges cannot "
              "necessarily be determined from header bounds alone.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", nargs="?", default=DEFAULT_DIRECTORY,
                        type=Path, help="Directory or individual LAS/LAZ tile")
    parser.add_argument("--recursive", action="store_true",
                        help="Include files in subdirectories")
    parser.add_argument("--output", type=Path,
                        help="Choose the text report's location")
    args = parser.parse_args()
    source = args.path.expanduser().resolve()

    if source.is_dir():
        candidates = source.rglob("*") if args.recursive else source.iterdir()
        files = sorted(p for p in candidates
                       if p.is_file() and p.suffix.lower() in (".las", ".laz"))
        report = args.output or source / "lidar_headers_report.txt"
    elif source.is_file() and source.suffix.lower() in (".las", ".laz"):
        files = [source]
        report = args.output or source.with_name(source.stem + "_header.txt")
    else:
        parser.error(f"Not a LAS/LAZ file or directory: {source}")

    if not files:
        parser.error(f"No LAS/LAZ files found in {source}")

    report = report.expanduser().resolve()
    if report.suffix.lower() != ".txt":
        parser.error("Output must be a .txt file (to protect the LiDAR data).")
    if not report.parent.is_dir():
        parser.error(f"Output directory does not exist: {report.parent}")

    failures = 0
    print(f"Found {len(files)} LiDAR files.")
    with report.open("w", encoding="utf-8") as out:
        print(f"Input: {source}\nNumber of files: {len(files)}", file=out)
        for i, path in enumerate(files, 1):
            print(f"[{i}/{len(files)}] {path.name}")
            print("\n" + "=" * 72, file=out)
            try:
                with redirect_stdout(out):
                    inspect_header(path)
            except Exception as exc:
                failures += 1
                print(f"ERROR: {path}: {exc}", file=out)
                print(f"  Error: {exc}")
        print(f"\nSUMMARY: {len(files)-failures} successful, {failures} failed.",
              file=out)

    print(f"Report saved to: {report}")
    print(f"Successful: {len(files)-failures}; failed: {failures}")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())

"""Reproduce the frozen INFO-I 501 Group 1 directory audit offline."""
from pathlib import Path
import subprocess
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parent
STEPS = [
    ("Audit archived directory data", "analysis/audit.py"),
    ("Generate the MySQL snapshot", "analysis/mysql_snapshot.py"),
    ("Run paired statistics and lookup-yield models", "analysis/course_analysis.py"),
    ("Reconcile independent reviews", "analysis/reconcile_reviews.py"),
    ("Check active-learning feasibility", "analysis/learning_curve.py", "data/verification_reconciled.csv"),
    ("Build the offline demonstration dashboard", "analysis/build_dashboard.py"),
    ("Build the patient-facing research prototype", "analysis/patient_demo.py"),
]


def main():
    # The repository includes the complete original source tree in one archive.
    # Extract it when running from the GitHub checkout rather than the extracted project.
    if not (ROOT / "analysis" / "audit.py").is_file():
        with ZipFile(ROOT / "project_source.zip") as archive:
            for path in archive.namelist():
                if not (ROOT / path).resolve().is_relative_to(ROOT):
                    raise ValueError(f"Unsafe archive path: {path}")
            archive.extractall(ROOT)
    for label, *args in STEPS:
        print(f"\n=== {label} ===", flush=True)
        subprocess.run([sys.executable, *args], cwd=ROOT, check=True)
    print("\nAudit finished. See results/, data/verification_reconciled.csv, I501_Directory_Audit_Dashboard.html, and Directory_Explorer.html.")


if __name__ == "__main__":
    main()

import re
import csv
import sys
import os

print(sys.argv)

def get_count(log, severity):
    # Prefer the final UVM report summary
    pattern = rf"^\s*#?\s*{severity}\s*:\s*(\d+)"
    match = re.search(pattern, log, re.MULTILINE)

    if match:
        return int(match.group(1))

    # Fallback: count individual UVM messages
    pattern = rf"^\s*#\s*{severity}\s+(?!:)"
    return len(re.findall(pattern, log, re.MULTILINE))


def analyze_registers(filename):

    with open(filename, "r", errors="replace") as file:
        log = file.read()

    registers = {}

    # Extract register read data
    read_pattern = (
        r"\b(\w+)\s+Read Data\s*=\s*([0-9a-fA-FxXzZ]+)"
    )

    for match in re.finditer(read_pattern, log):
        reg_name = match.group(1)
        read_data = match.group(2)

        registers.setdefault(reg_name, {})
        registers[reg_name]["read_data"] = read_data

    # Extract individual register test results
    test_pattern = r"\b(\w+)\s+TEST\s+(PASS|FAIL)\b"

    for match in re.finditer(test_pattern, log, re.IGNORECASE):
        reg_name = match.group(1)
        result = match.group(2).upper()

        registers.setdefault(reg_name, {})
        registers[reg_name]["test_result"] = result

    # Extract RAL-specific failures
    for line in log.splitlines():

        if "[RAL]" in line and "FAIL" in line.upper():

            match = re.search(
                r"\[RAL\]\s+(\w+)\s+FAIL",
                line,
                re.IGNORECASE
            )

            if match:
                reg_name = match.group(1)

                registers.setdefault(reg_name, {})
                registers[reg_name]["ral_status"] = "FAIL"

    # Display register report
    print("\n========== REGISTER ANALYSIS ==========")

    for reg_name, details in registers.items():

        print("\nRegister:", reg_name)
        print("Read Data:", details.get("read_data", "N/A"))
        print("Test Result:", details.get("test_result", "N/A"))
        print("RAL Status:", details.get("ral_status", "N/A"))

    # Generate separate register CSV
    with open("ral_register_report.csv", "w", newline="") as file:

        writer = csv.writer(file)

        writer.writerow([
            "Register",
            "Read Data",
            "Test Result",
            "RAL Status"
        ])

        for reg_name, details in registers.items():

            writer.writerow([
                reg_name,
                details.get("read_data", "N/A"),
                details.get("test_result", "N/A"),
                details.get("ral_status", "N/A")
            ])

    print("\nGenerated: ral_register_report.csv")

def analyze_log(filename, simulator_status=0):
    if not os.path.exists(filename):
        print("ERROR: Simulation log not found:", filename)
        return 1

    with open(filename, "r", errors="replace") as f:
        log = f.read()

    info = get_count(log, "UVM_INFO")
    warning = get_count(log, "UVM_WARNING")
    error = get_count(log, "UVM_ERROR")
    fatal = get_count(log, "UVM_FATAL")

    failed_tests = re.findall(
        r"\[.*?\]\s+.*?FAIL\b", log
    )

    result = (
        "FAIL"
        if error > 0 or fatal > 0 or failed_tests or simulator_status != 0
        else "PASS"
    )

    print("\n========== AUTOMATED RAL REPORT ==========")
    print("UVM_INFO    :", info)
    print("UVM_WARNING :", warning)
    print("UVM_ERROR   :", error)
    print("UVM_FATAL   :", fatal)
    print("Failed tests:", len(failed_tests))
    print("------------------------------------------")
    print("FINAL RESULT:", result)

    with open("ral_summary.csv", "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["Metric", "Count"])
        writer.writerow(["UVM_INFO", info])
        writer.writerow(["UVM_WARNING", warning])
        writer.writerow(["UVM_ERROR", error])
        writer.writerow(["UVM_FATAL", fatal])
        writer.writerow(["Failed tests", len(failed_tests)])
        writer.writerow(["Simulator exit status", simulator_status])
        writer.writerow(["Final result", result])

    if failed_tests:
        print("\nFailure details:")
        for failure in failed_tests:
            print(failure)

    print("\nCSV report generated: ral_summary.csv")

    return 1 if result == "FAIL" else 0

def analyze_coverage(filename):

    import re
    import csv

    coverage_metrics = {
        "Overall Coverage": None,
        "Address Coverage": None,
        "Operation Coverage": None,
        "Write Data Coverage": None,
        "Address x Operation Coverage": None
    }

    try:
        with open(filename, "r", errors="ignore") as log_file:
            log_content = log_file.read()

        # Extract coverage percentages from UVM log
        for metric in coverage_metrics:

            pattern = (
                re.escape(metric)
                + r"\s*=\s*([0-9]+(?:\.[0-9]+)?)\s*%"
            )

            match = re.search(pattern, log_content)

            if match:
                coverage_metrics[metric] = float(match.group(1))

        # Generate CSV report
        csv_filename = "ral_coverage_report.csv"

        with open(csv_filename, "w", newline="") as csv_file:

            writer = csv.writer(csv_file)

            writer.writerow([
                "Coverage Metric",
                "Coverage Percentage",
                "Status"
            ])

            for metric, percentage in coverage_metrics.items():

                if percentage is not None:
                    status = "FOUND"
                    value = percentage
                else:
                    status = "NOT FOUND"
                    value = ""

                writer.writerow([
                    metric,
                    value,
                    status
                ])

        # Generate readable text report
        txt_filename = "ral_coverage_report.txt"

        with open(txt_filename, "w") as report:

            report.write("=" * 55 + "\n")
            report.write("       UVM RAL FUNCTIONAL COVERAGE REPORT\n")
            report.write("=" * 55 + "\n\n")

            for metric, percentage in coverage_metrics.items():

                if percentage is not None:
                    report.write(
                        f"{metric:<35}: {percentage:.2f}%\n"
                    )
                else:
                    report.write(
                        f"{metric:<35}: NOT FOUND\n"
                    )

            report.write("\n" + "=" * 55 + "\n")

        # Print report summary in terminal
        print("\n========== RAL COVERAGE SUMMARY ==========")

        for metric, percentage in coverage_metrics.items():

            if percentage is not None:
                print(f"{metric:<35}: {percentage:.2f}%")
            else:
                print(f"{metric:<35}: NOT FOUND")

        print("\nCoverage reports generated:")
        print(f"  1. {csv_filename}")
        print(f"  2. {txt_filename}")

        missing = [
            metric for metric, percentage in coverage_metrics.items()
            if percentage is None
        ]

        if missing:
            print("\nWARNING: Some coverage metrics were not found.")
            print("Check the UVM coverage messages in sim.log.")

        print("==========================================\n")

    except FileNotFoundError:
        print(f"ERROR: Log file not found: {filename}")

    except Exception as error:
        print(f"Coverage analysis error: {error}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 ral_analyzer.py sim.log [simulator_status]")
        sys.exit(2)

    log_file = sys.argv[1]
    sim_status = int(sys.argv[2]) if len(sys.argv) > 2 else 0

    # Existing UVM analysis
    analyzer_status = analyze_log(log_file, sim_status)

    # New register analysis
    analyze_registers(log_file)
    analyze_coverage(log_file)

    sys.exit(analyzer_status)

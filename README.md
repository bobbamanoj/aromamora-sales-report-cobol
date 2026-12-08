# Aromamora PLC — Essential Oil Sales Report (COBOL)

![Language](https://img.shields.io/badge/Language-GnuCOBOL%203.2-blue)
![License](https://img.shields.io/badge/License-MIT-green)

A batch sales reporting system written in free-format **GnuCOBOL** (`AROMAMORA.cbl`) for **Aromamora PLC**. The program ingests fixed-width customer, oil catalog, and sales transaction flat files, validates and aggregates essential oil sales, sorts the results alphabetically by customer and oil name, and produces a paginated monthly sales report with customer subtotals and grand totals.

---

## Key Features

- **Multi-File Flat-File Processing:** Reads and joins `CDF.dat` (customers), `ODF.dat` (oils), and `SALES.dat` (transactions) using `LINE SEQUENTIAL` file organization.
- **Essential Oil Filtering:** Automatically filters out base/carrier oils (`B`-prefixed IDs) and processes only essential oil sales (`E`-prefixed IDs).
- **Unit Volume & Revenue Calculation:** Maps unit size codes (`1` = 2 ml, `2` = 5 ml, `3` = 9 ml) to calculate total volume sold (ml) and line revenue from per-ml pricing.
- **Input Validation & Error Handling:** Halts gracefully with non-zero exit code (`return-code = 1`) on missing customer/oil references, invalid unit size codes, or table capacity overflows.
- **In-Memory Sorting & Grouping:** Sorts records by `Customer Name` and `Oil Name`, consolidating duplicate `(Customer, Oil)` transactions into single summary lines.
- **Paginated Control-Break Reporting:** Formats `AROMAMORA-REPORT.txt` with page breaks (`49` lines per page), repeated column headers, customer-level subtotals, and overall totals.

---

## Repository Structure

```text
aromamora-sales-report-cobol/
├── AROMAMORA.cbl             # Main GnuCOBOL source program (free format)
├── CDF.dat                   # Input: Customer Master Data File
├── ODF.dat                   # Input: Oil Catalog & Pricing Data File
├── SALES.dat                 # Input: Sales Transaction Data File
├── AROMAMORA-REPORT.txt      # Output: Generated Monthly Essential Oil Sales Report
├── screenshots/              # Build, execution, and report screenshots
│   ├── compilation-and-execution.png
│   ├── report-page-1.png
│   └── report-final-totals.png
├── .gitignore                # Excludes compiled binaries and editor metadata
├── LICENSE                   # MIT License
└── README.md                 # Project documentation
```

---

## File Specifications

### 1. Customer Data File (`CDF.dat`)
Fixed-width `60`-byte line-sequential records (up to `1,000` entries):

| Field | Position | Length | Description |
| :--- | :---: | :---: | :--- |
| Customer ID | `1–5` | `5` | Unique 5-character customer identifier |
| Customer Name | `6–30` | `25` | Customer business name |
| Address / Status | `31–60` | `30` | Customer address or activity marker |

### 2. Oil Data File (`ODF.dat`)
Fixed-width `27`-byte line-sequential records (up to `30` essential oils):

| Field | Position | Length | Description |
| :--- | :---: | :---: | :--- |
| Oil ID | `1–3` | `3` | Oil code (`E##` = Essential Oil, `B##` = Base Oil) |
| Oil Name | `4–23` | `20` | Name of the oil |
| Cost per ml | `24–27` | `4` | Unit price in minor currency units (e.g., `0041` = `0.41`) |

### 3. Sales Transaction File (`SALES.dat`)
Fixed-width `12`-byte line-sequential records (up to `5,000` essential oil sales):

| Field | Position | Length | Description |
| :--- | :---: | :---: | :--- |
| Customer ID | `1–5` | `5` | Matching customer ID from `CDF.dat` |
| Oil ID | `6–8` | `3` | Matching oil ID from `ODF.dat` |
| Unit Size Code | `9` | `1` | `1` = 2 ml, `2` = 5 ml, `3` = 9 ml |
| Quantity | `10–12` | `3` | Number of units sold |

---

## Getting Started

### Prerequisites

- **[GnuCOBOL](https://gnucobol.sourceforge.io/)** (`cobc` 3.x recommended)

### Compile & Run

Ensure `CDF.dat`, `ODF.dat`, and `SALES.dat` are in your current working directory, then compile and execute:

**Windows (PowerShell):**
```powershell
cobc -x -free AROMAMORA.cbl -o AROMAMORA.exe
.\AROMAMORA.exe
```

**Linux / macOS:**
```bash
cobc -x -free AROMAMORA.cbl -o aromamora
./aromamora
```

Running the executable generates/updates `AROMAMORA-REPORT.txt` in the same directory.

---

## Sample Output

Excerpt from `AROMAMORA-REPORT.txt` generated from the included dataset:

```text
AROMAMORA PLC  ESSENTIAL OIL SALES  PAGE 0001  PROGRAMMER: BOBBA MANOJ

AROMAMORA PLC
ESSENTIAL OIL SALES REPORT
MONTHLY SALES


CUSTOMER NAME              OIL NAME               QTY SOLD (ML)       SALES VALUE
AROMANIACS                 CLOVE                           150                    112.50
                           PETITGRAIN                      100                     65.00

CUSTOMER TOTALS FOR AROMANIACS
  TOTAL QUANTITY SOLD (ML):           250
  TOTAL SALES VALUE:                   177.50
...
OVERALL TOTALS
TOTAL QUANTITY SOLD (ML):        48,944
TOTAL SALES VALUE:                77,957.65
```

---

## Screenshots

### Compilation & Execution
![Compilation and Execution](screenshots/compilation-and-execution.png)

### Report Output — Page 1
![Report Page 1](screenshots/report-page-1.png)

### Report Output — Final Totals
![Report Final Totals](screenshots/report-final-totals.png)

---

## Author

**Bobba Manoj**

## License

This project is licensed under the [MIT License](LICENSE).

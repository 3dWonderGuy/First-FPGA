"""Makes the pin page and the Vivado pin file from tools/pins.csv.

Run from the repo root after editing pins.csv:  python3 tools/make_pins.py
"""
import csv

rows = list(csv.DictReader(open("tools/pins.csv", newline="")))

page = ["# Find a pin", "",
        "Type a part, a pin or a word, such as `button`, `N20` or `servo`.", "",
        '<input id="pin-filter" type="search" placeholder="Filter pins..." '
        'aria-label="Filter pins">', "",
        "- **FPGA** pins go in your Vivado pin file (`.xdc`).",
        "- **Processor** pins (MIO) are used from C by number. "
        "They need no pin file.", "",
        "Ready-made pin file with every FPGA pin: "
        "[blackboard_revD.xdc](blackboard_revD.xdc). "
        "Uncomment only the lines you need.", "",
        "| Part | Pin | Side | Name in the pin file | Note |",
        "|---|---|---|---|---|"]
xdc = ["## Blackboard rev D, every FPGA pin.",
       "## Remove the # from the lines you need. The name in get_ports must",
       "## match the port name in your design.", ""]
for r in rows:
    name = f"`{r['name']}`" if r["name"] else ""
    page.append(f"| {r['part']} | **{r['pin']}** | {r['side']} | {name} | {r['note']} |")
    if r["side"] == "FPGA":
        std = "TMDS_33" if r["note"] == "TMDS_33" else "LVCMOS33"
        xdc.append(f"#set_property -dict {{PACKAGE_PIN {r['pin']} IOSTANDARD {std}}} "
                   f"[get_ports {{{r['name']}}}]  ;# {r['part']}")
page += ["", "Source: RealDigital's rev D self-test files. "
         "The schematic has not been checked yet."]
open("docs/reference/pins.md", "w").write("\n".join(page) + "\n")
open("docs/reference/blackboard_revD.xdc", "w").write("\n".join(xdc) + "\n")
print(len(rows), "pins written")

"""Review fixtures with --check, or apply the same policy with --write.

Only used by maintainers. Synthetic cases are keyed by httptest2 request hashes
so a refresh cannot import a new person's submission or change pagination.
"""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "tests/testthat/fixtures"
PAGES = "fd2949 7afe98 4df9fb 870461 ce7fae 4683e3 7ed5c2".split()


def table(data, rows, pages=1, count=None):
    if any(len(row) != len(data["header"]) for row in rows):
        raise ValueError("Unexpected filter schema")
    return dict(pages=pages, count=len(rows) if count is None else count,
                header=data["header"], rows=rows)


def submissions(path, data):
    _, page, query, _ = path.name.split("-")
    kind, number, total = {
        "9de7e0": ("ME", "44", 616), "11521d": ("A", "865", 78),
        "d2b646": ("I", "405", 72), "d5fde6": ("A", "5", 0)
    }[query]
    code = "SNME" if kind == "ME" else "SN"
    start = PAGES.index(page) * 100
    rows = []
    for i in range(start + 1, min(start + 100, total) + 1):
        parent = f"{number}/{kind}"
        citation = f"{i}/SN-{parent}" if kind == "ME" else f"{i}/SN"
        key = str(900000 + i)
        link = f"/gegenstand/XXVIII/{code}/{key}"
        author = (f'<a href="{link}">Testverein {i} ({citation})</a>' if i % 4
                  else f"Nicht-öffentliche Stellungnahme ({citation})")
        rows.append(["XXVIII", code, key, None, "01.03.2025", "2025-03-01T12:00:00",
                     author, "XXVIII", number, kind, "00000020250301", "20250301000000",
                     str(i % 7), None, None, citation, parent, None,
                     f"/gegenstand/XXVIII/{kind}/{number}", "P", key, str(i), "1"])
    return table(data, rows, (total + 99) // 100, total)


def submission_detail(path):
    number = int(path.name.split("-")[0])
    content = dict(gp_code="XXVIII", ityp=path.parent.name, inr=number)
    if number == 2446:
        content["documents"] = [dict(title="Test", documents=[
            dict(link="/dokument/test.pdf", type="PDF")])]
    else:
        content["statement"] = "<p>Beispiel zur EMRK.</p>" if number == 2458 else "<p>Test.</p>"
    return dict(content=content)


def participation(path, data):
    count = {"b74efe": 1403, "4432e0": 2, "c3a103": 516}[path.name.split("-")[2]]
    rows = []
    for i in range(1, count + 1):
        gp = "XXVIII" if count == 2 else "XXVII"
        kind = "ME" if count == 516 else ("A" if i % 2 else "I")
        year = "2025" if count == 2 else "2022"
        rows.append([gp, kind, f"{i:05}", None, f"01.03.{year}",
                     "Ministerialentwurf" if kind == "ME" else "Gesetzesinitiative",
                     f"Beispiel {i}", year + "0301", f"{i}/{kind}", str(i), "xxx",
                     {"ME": "MEG", "A": "A", "I": "BUA"}[kind], "xxx", "xxx",
                     f"/gegenstand/{gp}/{kind}/{i}", None, '["Bildung"]',
                     "ME" if kind == "ME" else "RGES", None, str((i - 1) * 68 % 101),
                     "0", "0", "P", "J" if count == 2 else "N", "J", "N", None])
    return table(data, rows)


def assembly(i):
    url = f"/gegenstand/BV/BVSITZ/{i}"
    return ["BV", "Bundesversammlung", "3", "XXVIII", None, None, *([None] * 6),
            "2025-03-01T00:00", "2025-03-01T00:00", "SI", "Sitzungen", "1",
            "AV", None, None, "01.03.2025", f"20250301{i:04}", f"Beispiel {i}", url,
            "N", "Nachtrag", "4", f"{i}/BVSITZ", url, None, None, None,
            f"{i}/BVSITZ", "J", str(i), None]


def select(obj, fields):
    return {key: obj[key] for key in fields.split() if key in obj}


def sanitize(path, data):
    group = path.parts[0]
    if group == "get_consultation_submissions":
        return submissions(path, data)
    if group == "sn_text":
        return submission_detail(path)
    if group == "get_participation":
        return participation(path, data)
    if group == "get_persons":
        return table(data, [
            ['["NR"]', "Abgeordnete zum Nationalrat", str(i), f"Kurz Test{i}",
             f"/person/{i}", "W", None, str(i), "person", f"Kurz Test{i}", None]
            for i in range(900001, 900005)])
    if path.parent.name == "person":
        obj = data["content"]
        content = dict(headingbox=select(obj["headingbox"], "title title_plain"))
        if "frueherenamen" in obj.get("personInfo", {}):
            content["personInfo"] = select(obj["personInfo"], "frueherenamen")
        if group == "get_mps_details":
            mandates = obj["biografie"]["mandatefunktionen"]["mandate"]
            content["biografie"] = dict(mandatefunktionen=dict(mandate=mandates))
        return dict(content=content)
    if group == "get_item_details":
        if path.parent.name == "GAST":
            return dict(content=dict(gp_code="XXVII", ityp="GAST", inr=2,
                        type="Gast", title="Beispiel", zitation="2/GAST", description="Test",
                        stages=[dict(date="01.03.2024", text="Beispiel", priority=1)]))
        content = select(data["content"], """
            type title zitation description gp_code ityp inr doktyp einlangen status
            phase stages documents names reference vote topics headwords eurovoc""")
        content.update(statementsstate="", approvalstate="")
        return dict(content=content)
    if group == "get_plenary_meetings" and path.name.startswith("701-4deaff-108599-"):
        return table(data, [assembly(i) for i in range(1, 20)])
    # Keep search keys and filter combinations. Use the same substitute subject
    # for repeat occurrences so deduplication and sampling remain meaningful.
    if group in ("get_items", "get_items_sample"):
        subject = 6
        for row in data["rows"]:
            row[6] = f"Beispiel {row[0]} {row[1]} {row[2]}"
            for col in (15, 19, 33, 34):
                row[col] = None
    elif path.name.startswith("25-"):
        subject = 5
        for row in data["rows"]:
            row[5] = f"Beispiel {row[0]} {row[1]} {row[2]}"
            row[12] = None
    elif group == "get_plenary_meetings":
        subject = 22
        for row in data["rows"]:
            if row[0] not in ("NR", "BR"):
                raise ValueError("Unreviewed chamber")
            if row[30] in ("J", "JPR", "J-BR", "JEU") or re.search(
                    r"/(J|JPR|J-BR|JEU)/", row[23] or ""):
                row[22] = f"Beispiel {row[32]}"
    else:
        return data
    if data["header"][subject]["label"] != "Betreff":
        raise ValueError("Unexpected subject column")
    return data


def review_capture(path, current, incoming):
    # Field positions drive the replacements below. Reject rearranged columns,
    # even when the subject happens to remain in its original position.
    if "header" in current:
        def schema(data):
            return [select(h, "rnr label feld_name") for h in data["header"]]

        if schema(incoming) != schema(current):
            raise ValueError(f"Review changed columns in {path}")
        if any(len(row) != len(current["header"]) for row in incoming["rows"]):
            raise ValueError(f"Review changed row width in {path}")
        # Keep reviewed field definitions. Only results and pagination change.
        incoming["header"] = current["header"]
        incoming = select(incoming, "pages count lastSync header rows")
    return incoming


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--capture", type=Path)
    args = parser.parse_args()
    source = args.capture or ROOT
    for f in source.rglob("*"):
        if not f.is_file():
            continue
        path = f.relative_to(source)
        target = ROOT / path
        if args.capture and not target.is_file():
            raise SystemExit(f"Unreviewed fixture path: {path}")
        if f.suffix != ".json":
            if f.suffix == ".html" and not f.stat().st_size:
                continue
            if f.suffix == ".R" and path.parts[0] == "aux_check_pad_intern_exists":
                continue  # Keep the existing reviewed HEAD errors.
            raise SystemExit(f"Unexpected recording format: {path}")
        raw = f.read_bytes()
        incoming = json.loads(raw)
        if args.capture:
            incoming = review_capture(path, json.loads(target.read_bytes()), incoming)
        clean = sanitize(path, incoming)
        if clean != json.loads(raw):
            if args.check:
                raise SystemExit(f"Unsanitized fixture: {path}")
            raw = (json.dumps(clean, ensure_ascii=False, indent=4) + "\n").encode()
        if args.capture or args.write:
            if target.read_bytes() != raw:
                target.write_bytes(raw)


if __name__ == "__main__":
    main()

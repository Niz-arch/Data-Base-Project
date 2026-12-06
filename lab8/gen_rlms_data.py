#!/usr/bin/env python3
# ============================================================
# gen_rlms_data.py -- Lab 8: generate a large RLMS dataset
#
# Usage:    python3 gen_rlms_data.py
# Output:   ./data/*.csv  (one file per table, no header row)
#
# The generator is deterministic (fixed seed): every group
# obtains exactly the same data, so query results -- though not
# execution times -- are comparable across machines.
# Requires only the Python standard library.
# ============================================================
import csv, os, random, sys
from datetime import datetime, timedelta

random.seed(2026)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")
os.makedirs(OUT, exist_ok=True)

# ---------- sizes ----------
N_PERSON      = 30_000      # 6,000 employees + 24,000 students
N_EMPLOYEE    = 6_000
N_LAB         = 40
N_PROJECT     = 2_000
N_BUDGET      = 3_000
N_MODEL       = 300
N_UNIT        = 20_000
N_CERT        = 60
N_CONSUMABLE  = 500
N_SUPPLIER    = 50
N_RESERVATION = 1_200_000
N_CONSUMES    = 400_000
N_MAINT       = 60_000
N_CALIB       = 40_000
N_HOLDS       = 15_000

def w(table, rows):
    path = os.path.join(OUT, table + ".csv")
    with open(path, "w", newline="") as f:
        csv.writer(f, lineterminator="\n").writerows(rows)
    print(f"{table:20s} {len(rows):>10,} rows")

NULL = r"\N"   # LOAD DATA reads \N as SQL NULL

def d(base, days):            # date string
    return (base + timedelta(days=days)).strftime("%Y-%m-%d")

def ts(base, seconds):        # datetime string
    return (base + timedelta(seconds=seconds)).strftime("%Y-%m-%d %H:%M:%S")

D0   = datetime(2015, 1, 1)
R0   = datetime(2025, 1, 1)          # reservation window start
SPAN = 730 * 24 * 3600               # two years, in seconds
NOW  = datetime(2026, 11, 20)

# ---------- Person / Student / Employee hierarchy ----------
first = ["Amina","Youssef","Fatima","Omar","Khadija","Mehdi","Sara","Hamza",
         "Leila","Karim","Nadia","Rachid","Imane","Tarik","Zineb","Anas",
         "Salma","Bilal","Houda","Nabil","Meryem","Adil","Rim","Soufiane"]
last  = ["El Amrani","Benali","Chraibi","Haddadi","Ouazzani","Berrada",
         "Tazi","El Fassi","Lahlou","Bennis","Idrissi","Alaoui","Sqalli",
         "Benjelloun","Kettani","Cherkaoui","Belkadi","Mansouri","Zouiten"]

person_rows = []
for pid in range(1, N_PERSON + 1):
    person_rows.append([pid, random.choice(first), random.choice(last),
                        f"user{pid}@um6p.ma", "UM6P",
                        d(D0, random.randint(0, 4000)), NULL])
w("Person", person_rows)
del person_rows

# employees: pid 1..6000; pid 1 is the Dean
positions  = (["dean"] + ["faculty"]*1_200 + ["scientist"]*500 +
              ["postdoc"]*800 + ["secretary"]*300 + ["accountant"]*200 +
              ["technician"]*2_000 + ["engineer"]*700 + ["lab manager"]*299)
assert len(positions) == N_EMPLOYEE
FACULTY  = [p for p in range(1, N_EMPLOYEE+1) if positions[p-1] == "faculty"]
ACADEMIC = [p for p in range(1, N_EMPLOYEE+1)
            if positions[p-1] in ("faculty", "scientist", "postdoc")]
ADMIN    = [p for p in range(1, N_EMPLOYEE+1)
            if positions[p-1] in ("dean", "secretary", "accountant")]
TECH     = [p for p in range(1, N_EMPLOYEE+1)
            if positions[p-1] in ("technician", "engineer", "lab manager")]

emp_rows = []
for p in range(1, N_EMPLOYEE + 1):
    pos = positions[p-1]
    if pos == "dean":
        sup = NULL
    elif pos in ("faculty", "secretary", "accountant"):
        sup = 1                                   # report to the Dean
    else:
        sup = random.choice(FACULTY)
    emp_rows.append([p, f"+2126{random.randint(10_000_000, 99_999_999)}",
                     f"B{random.randint(1,8)}-{random.randint(100,499)}",
                     pos, sup])
w("Employee", emp_rows)
w("Academic",       [[p] for p in ACADEMIC])
w("Administrative", [[p] for p in ADMIN])
w("Technical",      [[p] for p in TECH])
w("Faculty",        [[p] for p in FACULTY])

STUDENTS = list(range(N_EMPLOYEE + 1, N_PERSON + 1))
w("Student", [[p, random.choice(["BSc","BEng","MSc","PhD"])] for p in STUDENTS])
w("Advises", [[random.choice(ACADEMIC), p] for p in STUDENTS])

# ---------- Laboratories ----------
buildings   = ["Riad5","Riad6","Atlas1","Atlas2","Toubkal","Dayet","Menara","Agdal"]
disciplines = ["Physics","Chemistry","Biology","Materials","Robotics",
               "Energy","Agritech","Computing"]
lab_rows = [[1, "Physics Laboratory", "Riad5", "R-101", "Physics",
             random.choice(FACULTY)]]
for L in range(2, N_LAB + 1):
    lab_rows.append([L, f"{random.choice(disciplines)} Lab {L}",
                     random.choice(buildings), f"R-{random.randint(100,499)}",
                     random.choice(disciplines), random.choice(FACULTY)])
w("Laboratory", lab_rows)

att = {(p, random.randint(1, N_LAB)) for p in range(1, N_EMPLOYEE + 1)}
att |= {(p, random.randint(1, N_LAB)) for p in random.sample(STUDENTS, 7_200)}
w("Attached", sorted(att))

# ---------- Projects, budgets ----------
pstat = ["Active"]*50 + ["Completed"]*30 + ["Proposed"]*10 + \
        ["Suspended"]*5 + ["Cancelled"]*5
PROJ = [f"P{i:05d}" for i in range(1, N_PROJECT + 1)]
w("ResearchProject",
  [[c, f"Research initiative {c}", d(D0, random.randint(3000, 4200)),
    d(D0, random.randint(4300, 5500)), random.choice(pstat)] for c in PROJ])

part = []
for c in PROJ:
    members = random.sample(range(1, N_PERSON + 1), 3)
    part.append([members[0], c, "PI"])
    part += [[m, c, random.choice(["Co-PI", "Collaborator"])]
             for m in members[1:]]
w("Participates", part)

BUD = [f"BL{i:05d}" for i in range(1, N_BUDGET + 1)]
w("Budget", [[b, random.randint(50, 5000) * 1000,
              random.randint(0, 40) * 1000, d(D0, 3650),
              d(D0, 4700), random.choice(ACADEMIC)] for b in BUD])
w("FundsPrj", sorted({(random.choice(BUD), c) for c in PROJ} |
                     {(random.choice(BUD), random.choice(PROJ))
                      for _ in range(1000)}))
w("FundsLab", sorted({(random.choice(BUD), L) for L in range(1, N_LAB + 1)} |
                     {(random.choice(BUD), random.randint(1, N_LAB))
                      for _ in range(40)}))

# ---------- Equipment ----------
cats = ["Optical Microscope","Thermometer","3D Printer","Spectrometer",
        "Centrifuge","Oscilloscope","Chromatograph","Laser Cutter",
        "pH Meter","Balance","Incubator","Autoclave","Furnace","Drone",
        "Power Supply","Signal Generator","Camera","Sensor Kit",
        "Robot Arm","GPU Server"]
makers = ["Olympus","Fluke","Prusa Research","Horiba","Eppendorf","Keysight",
          "Agilent","Trotec","Hanna","Mettler Toledo","Thermo Fisher","NVIDIA"]
model_rows = [[1, "BX53", "Olympus", "Optical Microscope", "dust-free", 1],
              [2, "Fluke 1524", "Fluke", "Thermometer", "standard", 0],
              [3, "Prusa XL", "Prusa Research", "3D Printer", "ventilated", 1],
              [4, "Spectro X", "Horiba", "Spectrometer", "dark room", 1]]
for m in range(5, N_MODEL + 1):
    model_rows.append([m, f"Model {m}", random.choice(makers),
                       random.choice(cats),
                       random.choice(["standard","ventilated","dust-free",
                                      "temperature-controlled"]),
                       1 if random.random() < 0.3 else 0])
w("EquipmentModel", model_rows)
MANDATORY = [r[0] for r in model_rows if r[5] == 1]

ustat = ["InService"]*85 + ["UnderMaintenance"]*7 + ["OutOfService"]*5 + \
        ["Retired"]*3
UNITS = [f"U{i:06d}" for i in range(1, N_UNIT + 1)]
w("EquipmentUnit",
  [[u, d(D0, random.randint(0, 4200)), random.randint(500, 400_000),
    random.choice(ustat), 1 if random.random() < 0.4 else 0,
    random.randint(1, N_MODEL), random.randint(1, N_LAB)] for u in UNITS])

CERTS = [f"C{i:03d}" for i in range(1, N_CERT + 1)]
w("Certification", [[c, f"Safety certification {c}", "UM6P-HSE",
                     random.choice([12, 24, 36]),
                     random.choice(["basic","intermediate","advanced"])]
                    for c in CERTS])
w("Requires", sorted({(m, random.choice(CERTS)) for m in MANDATORY}))
holds = {(random.randint(1, N_PERSON), random.choice(CERTS))
         for _ in range(N_HOLDS)}
w("Holds", [[p, c, d(D0, 3800), d(D0, 3800 + 730), NULL] for p, c in holds])

# ---------- Reservations (the large fact table) ----------
purposes = ["routine sample analysis","project experiment","calibration run",
            "thesis data collection","prototype fabrication","demo session",
            "materials testing","sensor characterization","imaging session",
            "training workshop"]
rstat = ["Completed"]*55 + ["Approved"]*15 + ["Pending"]*10 + \
        ["Rejected"]*10 + ["Cancelled"]*10
COMPLETED = []
n_rv = 0
with open(os.path.join(OUT, "Reservation.csv"), "w", newline="") as fr, \
     open(os.path.join(OUT, "Reserves.csv"),    "w", newline="") as fv:
    wr, wv = csv.writer(fr, lineterminator="\n"), csv.writer(fv, lineterminator="\n")
    for r in range(1, N_RESERVATION + 1):
        start_s  = random.randint(0, SPAN)
        start    = R0 + timedelta(seconds=start_s - start_s % 3600)
        status   = random.choice(rstat)
        if start > NOW and status == "Completed":
            status = "Approved"                  # no completed future bookings
        if status == "Completed":
            COMPLETED.append(r)
        dur      = random.randint(1, 72) * 3600
        approver = random.choice(ADMIN) \
                   if status in ("Approved", "Completed", "Rejected") else NULL
        wr.writerow([r, ts(start, -random.randint(1, 30) * 86_400),
                     ts(start, 0), ts(start, dur), random.choice(purposes),
                     status, random.randint(1, N_PERSON),
                     random.choice(PROJ), approver])
        if random.random() < 0.3:
            u1, u2 = random.sample(UNITS, 2)
            wv.writerow([r, u1]); wv.writerow([r, u2]); n_rv += 2
        else:
            wv.writerow([r, random.choice(UNITS)]); n_rv += 1
print(f"{'Reservation':20s} {N_RESERVATION:>10,} rows")
print(f"{'Reserves':20s} {n_rv:>10,} rows")

# ---------- Consumables, stocks, consumption ----------
w("Consumable", [[i, f"Consumable {i}",
                  random.choice(["mL","g","unit","box"]),
                  random.choice(["none","low","moderate","high"]),
                  random.randint(10, 500)] for i in range(1, N_CONSUMABLE+1)])
w("Supplier", [[i, f"Supplier {i}", f"sales{i}@supplier.ma",
                f"+2125{random.randint(10_000_000, 99_999_999)}"]
               for i in range(1, N_SUPPLIER + 1)])

stock_pairs, stock_rows = [], []
for L in range(1, N_LAB + 1):
    for c in random.sample(range(1, N_CONSUMABLE + 1), 50):
        stock_pairs.append((L, c))
        stock_rows.append([L, c, random.randint(0, 2000), d(D0, 4200),
                           random.choice(["ambient","cold","dry"]),
                           random.choice(TECH), d(D0, 3900)])
w("Stocks", stock_rows)
supp_keys = {(random.randint(1, N_SUPPLIER), random.randint(1, N_CONSUMABLE),
              random.randint(1, N_LAB)) for _ in range(1_500)}
w("Supplies", [[s, c, L, round(random.uniform(1, 900), 2)]
               for (s, c, L) in sorted(supp_keys)])

cons = []
for r in random.sample(COMPLETED, N_CONSUMES):
    L, c = random.choice(stock_pairs)
    cons.append([r, L, c, round(random.uniform(0.5, 50), 2)])
w("Consumes", cons)

# ---------- Maintenance and calibration ----------
maint = {}
while len(maint) < N_MAINT:
    k = (random.choice(UNITS), random.randint(0, SPAN) // 3600 * 3600)
    maint[k] = None
w("Maintenance",
  [[u, ts(R0, s), ts(R0, s + random.randint(1, 48) * 3600),
    random.choice(["Preventive","Corrective"]), "scheduled intervention",
    random.randint(100, 20_000),
    random.choice(["Resolved","FollowUpRequired"]), random.choice(TECH)]
   for (u, s) in maint])

calib = {(random.choice(UNITS), random.randint(0, 680))
         for _ in range(int(N_CALIB * 1.05))}
w("CalibrationRecord",
  [[u, d(R0, day), random.choice(["standard","precision"]),
    random.choice(["Pass","Pass","Pass","Adjusted","Fail"]),
    d(R0, day + 180), NULL] for (u, day) in sorted(calib)[:N_CALIB]])

print("\nDone. CSV files are in", OUT)

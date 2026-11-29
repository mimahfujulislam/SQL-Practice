#!/usr/bin/env python3
"""
Generate the Meridian Market practice dataset.

The output is fully deterministic (fixed random seed), so every learner gets
exactly the same rows and the expected results in the solutions stay valid.

Outputs
  dataset/csv/<table>.csv          one CSV per table (header row, comma separated)
  setup/database_setup.sql         schema + INSERT statements (one-file setup)

Usage (from the repository root)
  python3 scripts/generate_dataset.py

You do NOT need to run this script to use the repository: the generated
files are already committed. It is included for transparency and so you
can tweak the data if you want to.
"""

import csv
import os
import random
from datetime import date, timedelta
from decimal import Decimal, ROUND_HALF_UP

random.seed(2024)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV_DIR = os.path.join(ROOT, "dataset", "csv")
SETUP_FILE = os.path.join(ROOT, "setup", "database_setup.sql")
SCHEMA_FILE = os.path.join(ROOT, "dataset", "schema.sql")

START = date(2023, 1, 1)
END = date(2024, 12, 31)


def money(x):
    return Decimal(str(x)).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


def rand_date(a, b):
    return a + timedelta(days=random.randint(0, (b - a).days))


# ---------------------------------------------------------------------------
# categories
# ---------------------------------------------------------------------------
categories = [
    (1, "Electronics", "Phones, audio, computers and accessories"),
    (2, "Home & Kitchen", "Cookware, appliances and home essentials"),
    (3, "Books", "Fiction, non-fiction and technical books"),
    (4, "Sports & Outdoors", "Fitness equipment and outdoor gear"),
    (5, "Beauty & Personal Care", "Skincare, haircare and grooming"),
    (6, "Toys & Games", "Board games, puzzles and kids' toys"),
    (7, "Office Supplies", "Stationery, desk accessories and furniture"),
    (8, "Grocery & Gourmet", "Coffee, tea, snacks and pantry items"),
]

# ---------------------------------------------------------------------------
# suppliers
# ---------------------------------------------------------------------------
suppliers = [
    (1, "Lumen Electronics Ltd", "sales@lumen-electronics.example.com", "China", "Shenzhen"),
    (2, "Apex Components Inc", "orders@apexcomponents.example.com", "USA", "San Jose"),
    (3, "BrightHome Goods", "hello@brighthome.example.com", "USA", "Columbus"),
    (4, "Harbor Kitchenware", None, "Germany", "Hamburg"),
    (5, "Northfield Publishing", "trade@northfield.example.com", "UK", "London"),
    (6, "Summit Outdoor Co", "wholesale@summitoutdoor.example.com", "Canada", "Calgary"),
    (7, "Velocity Sports Supply", "info@velocitysports.example.com", "USA", "Portland"),
    (8, "Silverline Beauty", "partners@silverline.example.com", "France", "Lyon"),
    (9, "Pinecrest Toys", None, "USA", "Denver"),
    (10, "Orion Office Supply", "b2b@orionoffice.example.com", "India", "Pune"),
    (11, "GreenLeaf Organics", "supply@greenleaf.example.com", "India", "Bengaluru"),
    (12, "Pacific Trade Partners", "contact@pacifictrade.example.com", "Australia", "Sydney"),
]

# ---------------------------------------------------------------------------
# products: (name, category_id, supplier_id or None, list price)
# ---------------------------------------------------------------------------
product_specs = [
    # Electronics
    ("Wireless Noise-Cancelling Headphones", 1, 1, 199.99),
    ("Bluetooth Portable Speaker", 1, 1, 79.99),
    ("USB-C Fast Charger 65W", 1, 2, 39.99),
    ("Mechanical Gaming Keyboard", 1, 2, 129.99),
    ("Wireless Ergonomic Mouse", 1, 2, 49.99),
    ("27-inch 4K Monitor", 1, 1, 349.99),
    ("Smart Fitness Watch", 1, 1, 249.00),
    ("Wireless Earbuds Pro", 1, 1, 149.99),
    ("1TB Portable SSD", 1, 2, 109.99),
    ("HD Webcam 1080p", 1, 2, 69.99),
    # Home & Kitchen
    ("Stainless Steel Cookware Set", 2, 4, 189.00),
    ("Electric Kettle 1.7L", 2, 4, 44.99),
    ("Cast Iron Skillet 12-inch", 2, 4, 39.50),
    ("Air Fryer 5.5L", 2, 3, 119.99),
    ("Memory Foam Pillow", 2, 3, 34.99),
    ("Bamboo Cutting Board Set", 2, 3, 29.99),
    ("Espresso Machine", 2, 4, 299.00),
    ("Cotton Bath Towel Set", 2, 3, 49.99),
    # Books
    ("The Data Detective's Handbook", 3, 5, 24.99),
    ("SQL for Analysts: A Practical Guide", 3, 5, 39.99),
    ("The Silent Orchard (Novel)", 3, 5, 16.99),
    ("Mindful Leadership", 3, 5, 21.50),
    ("Cooking Through the Seasons", 3, 5, 32.00),
    ("Python Projects for Beginners", 3, 5, 34.99),
    ("The Last Lighthouse (Novel)", 3, 5, 14.99),
    # Sports & Outdoors
    ("Yoga Mat Premium 6mm", 4, 7, 39.99),
    ("Adjustable Dumbbell Pair", 4, 7, 229.00),
    ("Insulated Water Bottle 1L", 4, 6, 27.99),
    ("2-Person Camping Tent", 4, 6, 159.99),
    ("Trail Running Shoes", 4, 7, 119.00),
    ("Resistance Band Set", 4, 7, 24.99),
    ("Hiking Backpack 40L", 4, 6, 89.99),
    # Beauty & Personal Care
    ("Vitamin C Face Serum", 5, 8, 29.99),
    ("Hydrating Night Cream", 5, 8, 34.50),
    ("Electric Toothbrush", 5, 12, 59.99),
    ("Argan Oil Shampoo", 5, 8, 18.99),
    ("Men's Grooming Kit", 5, 12, 44.99),
    ("Mineral Sunscreen SPF 50", 5, 8, 22.00),
    ("Hair Dryer Ionic 1800W", 5, 12, 79.00),
    # Toys & Games
    ("Strategy Board Game: Empires", 6, 9, 49.99),
    ("1000-Piece Jigsaw Puzzle", 6, 9, 19.99),
    ("Remote Control Racing Car", 6, 9, 64.99),
    ("Building Blocks Starter Kit", 6, 9, 39.99),
    ("Family Card Game Night", 6, 9, 14.99),
    ("STEM Robotics Kit", 6, 2, 89.99),
    # Office Supplies
    ("Ergonomic Office Chair", 7, 10, 279.00),
    ("Standing Desk Converter", 7, 10, 189.99),
    ("Gel Pen Set (24 pack)", 7, 10, 12.99),
    ("Hardcover Notebook A5", 7, 10, 15.50),
    ("Desk Organizer Bamboo", 7, None, 26.99),
    ("LED Desk Lamp", 7, 3, 42.00),
    ("Wireless Label Printer", 7, 2, 99.99),
    # Grocery & Gourmet
    ("Single-Origin Coffee Beans 1kg", 8, 11, 32.99),
    ("Organic Green Tea (100 bags)", 8, 11, 14.99),
    ("Dark Chocolate Gift Box", 8, None, 24.99),
    ("Extra Virgin Olive Oil 1L", 8, 11, 19.99),
    ("Mixed Nuts Variety Pack", 8, None, 17.49),
    ("Raw Wildflower Honey 500g", 8, 11, 12.99),
    ("Gourmet Spice Collection", 8, 12, 39.00),
    ("Matcha Powder Ceremonial Grade", 8, 11, 28.50),
]

discontinued_names = {
    "HD Webcam 1080p",
    "Cotton Bath Towel Set",
    "The Last Lighthouse (Novel)",
    "Family Card Game Night",
    "Hardcover Notebook A5",
}
launched_2024 = {
    "Wireless Earbuds Pro",
    "Matcha Powder Ceremonial Grade",
    "STEM Robotics Kit",
    "Mineral Sunscreen SPF 50",
}
never_sold = {"Wireless Label Printer", "Gourmet Spice Collection"}  # launched late Dec 2024

products = []
quality = {}  # product_id -> rating bias
for pid, (name, cat, sup, price) in enumerate(product_specs, start=1):
    cost = money(price * random.uniform(0.42, 0.68))
    if name in never_sold:
        launch = date(2024, 12, 27) if name == "Wireless Label Printer" else date(2024, 12, 30)
    elif name in launched_2024:
        launch = rand_date(date(2024, 2, 1), date(2024, 7, 31))
    else:
        launch = rand_date(date(2019, 1, 1), date(2022, 10, 31))
    disc = name in discontinued_names
    stock = 0 if disc else random.choice(
        [random.randint(0, 15), random.randint(20, 150), random.randint(150, 600)]
    )
    products.append(
        dict(
            product_id=pid,
            product_name=name,
            category_id=cat,
            supplier_id=sup,
            unit_price=money(price),
            cost_price=cost,
            stock_quantity=stock,
            launch_date=launch,
            is_discontinued=disc,
        )
    )
    quality[pid] = random.choice([-1.2, -0.4, 0, 0, 0.3, 0.5, 0.7])

# ---------------------------------------------------------------------------
# customers
# ---------------------------------------------------------------------------
first_m = ["James", "Liam", "Noah", "Ethan", "Lucas", "Mason", "Arjun", "Rohan", "Oliver", "Jack",
           "Leon", "Felix", "Henry", "Samuel", "Daniel", "Aarav", "William", "Thomas", "Max", "Ryan",
           "Benjamin", "Vikram", "Jonas", "Harry", "Matthew"]
first_f = ["Emma", "Olivia", "Ava", "Sophia", "Mia", "Isla", "Priya", "Ananya", "Charlotte", "Amelia",
           "Hannah", "Lena", "Grace", "Chloe", "Zoe", "Ella", "Lily", "Sara", "Meera", "Ruby",
           "Emily", "Clara", "Aisha", "Nora", "Freya"]
last_names = ["Smith", "Johnson", "Brown", "Taylor", "Wilson", "Martin", "Anderson", "Clark", "Lewis",
              "Walker", "Patel", "Sharma", "Gupta", "Singh", "Iyer", "Müller", "Schmidt", "Fischer",
              "Weber", "Wagner", "Thompson", "White", "Harris", "Roberts", "Evans", "Campbell", "Murphy",
              "O'Brien", "Kelly", "Nguyen", "Chen", "Lee", "Garcia", "Rodriguez", "Lopez", "Tremblay",
              "Roy", "Gagnon", "Mitchell", "King", "Young", "Hughes", "Edwards", "Reddy", "Nair",
              "Becker", "Hoffmann", "Scott", "Baker", "Hall"]

locations = {
    "USA": [("New York", "NY"), ("Los Angeles", "CA"), ("Chicago", "IL"), ("Houston", "TX"),
            ("Seattle", "WA"), ("Austin", "TX"), ("Boston", "MA"), ("Miami", "FL"),
            ("Denver", "CO"), ("San Francisco", "CA")],
    "Canada": [("Toronto", "ON"), ("Vancouver", "BC"), ("Montreal", "QC"), ("Calgary", "AB")],
    "UK": [("London", None), ("Manchester", None), ("Birmingham", None), ("Edinburgh", None)],
    "Germany": [("Berlin", None), ("Munich", None), ("Hamburg", None), ("Frankfurt", None)],
    "India": [("Mumbai", "Maharashtra"), ("Bengaluru", "Karnataka"), ("Delhi", "Delhi"),
              ("Pune", "Maharashtra"), ("Hyderabad", "Telangana")],
    "Australia": [("Sydney", "NSW"), ("Melbourne", "VIC"), ("Brisbane", "QLD"), ("Perth", "WA")],
}
country_weights = [("USA", 40), ("Canada", 12), ("UK", 14), ("Germany", 10), ("India", 14), ("Australia", 10)]
phone_prefix = {"USA": "+1", "Canada": "+1", "UK": "+44", "Germany": "+49", "India": "+91", "Australia": "+61"}
domains = ["example.com", "example.org", "example.net", "mail.example.com"]


def ascii_email(s):
    return (s.lower().replace("ü", "u").replace("'", "").replace(" ", ""))


N_CUSTOMERS = 260
customers = []
used_emails = set()
for cid in range(1, N_CUSTOMERS + 1):
    g = random.choices(["M", "F", None], [47, 48, 5])[0]
    fn = random.choice(first_m if g == "M" else first_f if g == "F" else first_m + first_f)
    ln = random.choice(last_names)
    country = random.choices([c for c, _ in country_weights], [w for _, w in country_weights])[0]
    city, state = random.choice(locations[country])
    base = f"{ascii_email(fn)}.{ascii_email(ln)}"
    email = f"{base}@{random.choice(domains)}"
    n = 2
    while email in used_emails:
        email = f"{base}{n}@{random.choice(domains)}"
        n += 1
    used_emails.add(email)
    phone = None if random.random() < 0.15 else f"{phone_prefix[country]} {random.randint(200, 999)} {random.randint(100, 999)} {random.randint(1000, 9999)}"
    dob = None if random.random() < 0.10 else rand_date(date(1955, 1, 1), date(2005, 12, 31))
    # most customers sign up before the order window; some during it; a few at the very end
    r = random.random()
    if r < 0.45:
        signup = rand_date(date(2021, 1, 1), date(2022, 12, 31))
    elif r < 0.95:
        signup = rand_date(date(2023, 1, 1), date(2024, 10, 31))
    else:
        signup = rand_date(date(2024, 11, 15), date(2024, 12, 31))
    tier = random.choices([None, "Bronze", "Silver", "Gold", "Platinum"], [30, 30, 22, 13, 5])[0]
    customers.append(
        dict(customer_id=cid, first_name=fn, last_name=ln, email=email, phone=phone, gender=g,
             date_of_birth=dob, city=city, state=state, country=country, signup_date=signup,
             loyalty_tier=tier)
    )

# ~15 customers who never order (beyond the late sign-ups who also rarely order)
inactive = set(random.sample(range(1, N_CUSTOMERS + 1), 15))
activity = {c["customer_id"]: (0 if c["customer_id"] in inactive else random.paretovariate(1.6))
            for c in customers}

# ---------------------------------------------------------------------------
# employees
# ---------------------------------------------------------------------------
employees = [
    (1, "Olivia", "Bennett", "Chief Executive Officer", "Executive", None, date(2018, 3, 1), 245000),
    (2, "Marcus", "Hale", "VP of Sales", "Sales", 1, date(2018, 6, 15), 168000),
    (3, "Priya", "Raman", "VP of Operations", "Operations", 1, date(2018, 9, 3), 162000),
    (4, "Daniel", "Okafor", "Head of Customer Support", "Support", 1, date(2019, 2, 11), 118000),
    (5, "Sophie", "Laurent", "Sales Manager", "Sales", 2, date(2019, 5, 20), 112000),
    (6, "Kenji", "Watanabe", "Sales Manager", "Sales", 2, date(2019, 8, 5), 109000),
    (7, "Ava", "Martinez", "Sales Associate", "Sales", 5, date(2020, 1, 13), 64000),
    (8, "Ethan", "Brooks", "Sales Associate", "Sales", 5, date(2020, 9, 28), 61500),
    (9, "Isabella", "Rossi", "Sales Associate", "Sales", 5, date(2021, 4, 6), 58000),
    (10, "Rahul", "Mehta", "Sales Associate", "Sales", 6, date(2021, 7, 19), 57500),
    (11, "Hannah", "Schulz", "Sales Associate", "Sales", 6, date(2022, 3, 14), 55000),
    (12, "Jack", "Thompson", "Sales Associate", "Sales", 6, date(2023, 2, 1), 52000),
    (13, "Carlos", "Mendes", "Warehouse Manager", "Operations", 3, date(2019, 11, 4), 78000),
    (14, "Grace", "Kim", "Warehouse Associate", "Operations", 13, date(2021, 5, 17), 44000),
    (15, "Tom", "Fletcher", "Warehouse Associate", "Operations", 13, date(2022, 8, 22), 42500),
    (16, "Amara", "Nwosu", "Support Specialist", "Support", 4, date(2020, 6, 1), 51000),
    (17, "Lucas", "Moreau", "Support Specialist", "Support", 4, date(2022, 10, 10), 48500),
    (18, "Zoe", "Campbell", "Data Analyst", "Operations", 3, date(2024, 2, 5), 72000),
]
emp_rows = [dict(employee_id=e[0], first_name=e[1], last_name=e[2],
                 email=f"{e[1].lower()}.{e[2].lower()}@meridianmarket.example.com",
                 job_title=e[3], department=e[4], manager_id=e[5], hire_date=e[6],
                 salary=money(e[7])) for e in employees]
emp_hire = {e[0]: e[6] for e in employees}
sales_staff = [5, 6, 7, 8, 9, 10, 11, 12]
sales_weights = [2, 2, 10, 9, 8, 8, 7, 6]

# ---------------------------------------------------------------------------
# orders, order_items, payments, reviews
# ---------------------------------------------------------------------------
month_factor = {1: 0.8, 2: 0.75, 3: 0.9, 4: 0.9, 5: 0.95, 6: 1.0, 7: 1.05, 8: 1.0,
                9: 0.95, 10: 1.05, 11: 1.6, 12: 1.9}
codes = {"WELCOME10": 0.10, "LOYAL5": 0.05, "SUMMER15": 0.15, "BFRIDAY25": 0.25, "HOLIDAY20": 0.20}
review_texts = {
    5: ["Absolutely love it!", "Exceeded my expectations.", "Great quality, would buy again.",
        "Perfect gift, highly recommend.", "Five stars, fast delivery too."],
    4: ["Very good overall.", "Solid product for the price.", "Works well, minor issues.",
        "Happy with this purchase."],
    3: ["It's okay, nothing special.", "Average quality.", "Does the job but could be better."],
    2: ["Disappointed with the quality.", "Not as described.", "Stopped working after a few weeks."],
    1: ["Terrible, requesting a refund.", "Arrived damaged.", "Waste of money."],
}

orders, items, payments, reviews = [], [], [], []
reviewed_pairs = set()
oid = iid = pay_id = rev_id = 0
day = START
while day <= END:
    rate = 1.85 * month_factor[day.month] * (1.25 if day.year == 2024 else 1.0)
    if day.weekday() >= 5:
        rate *= 1.15
    n_orders = sum(1 for _ in range(6) if random.random() < rate / 6)
    for _ in range(n_orders):
        eligible = [c for c in customers if c["signup_date"] <= day and activity[c["customer_id"]] > 0]
        cust = random.choices(eligible, [activity[c["customer_id"]] for c in eligible])[0]
        oid += 1
        channel = random.choices(["Web", "Mobile", "In-Store"], [50, 30, 20])[0]
        if channel == "In-Store":
            staff = [s for s in sales_staff if emp_hire[s] <= day]
            emp = random.choices(staff, [sales_weights[sales_staff.index(s)] for s in staff])[0]
        else:
            emp = random.choice([s for s in sales_staff if emp_hire[s] <= day]) if random.random() < 0.08 else None

        # status depends on how close to the end of the data window the order is
        if day <= date(2024, 12, 14):
            status = random.choices(["Delivered", "Cancelled", "Returned"], [86, 7, 7])[0]
        elif day <= date(2024, 12, 24):
            status = random.choices(["Shipped", "Delivered", "Cancelled"], [60, 30, 10])[0]
        else:
            status = random.choices(["Processing", "Shipped", "Cancelled"], [70, 20, 10])[0]
        if status in ("Processing", "Cancelled"):
            shipped = None
        elif channel == "In-Store":
            shipped = day
        else:
            shipped = day + timedelta(days=random.choices([1, 2, 3, 4, 5, 7], [20, 30, 25, 12, 8, 5])[0])
            if shipped > END:
                shipped = None
                status = "Processing"

        # promo code
        code = None
        if random.random() < 0.22:
            options = ["WELCOME10", "LOYAL5"]
            if day.month in (6, 7, 8):
                options.append("SUMMER15")
            if day.month == 11 and day.day >= 20:
                options += ["BFRIDAY25"] * 3
            if day.month == 12:
                options += ["HOLIDAY20"] * 2
            code = random.choice(options)

        # line items
        avail = [p for p in products if p["launch_date"] <= day
                 and not (p["is_discontinued"] and day > date(2024, 5, 31))]
        n_lines = random.choices([1, 2, 3, 4, 5], [40, 30, 17, 9, 4])[0]
        chosen = random.sample(avail, min(n_lines, len(avail)))
        subtotal = Decimal("0")
        for p in chosen:
            iid += 1
            qmax = 5 if p["unit_price"] < 30 else 2
            qty = random.choices(range(1, qmax + 1), [60, 25, 10, 3, 2][:qmax])[0]
            price = p["unit_price"] if day.year == 2024 else money(float(p["unit_price"]) * 0.95)
            if code:
                disc = money(codes[code])
            else:
                disc = random.choices([Decimal("0.00"), Decimal("0.05"), Decimal("0.10")], [85, 9, 6])[0]
            items.append(dict(order_item_id=iid, order_id=oid, product_id=p["product_id"],
                              quantity=qty, unit_price=price, discount=disc))
            subtotal += money(price * qty * (1 - disc))

            if status == "Delivered" and random.random() < 0.22 \
                    and (cust["customer_id"], p["product_id"]) not in reviewed_pairs:
                rdate = shipped + timedelta(days=random.randint(3, 40))
                if rdate <= END:
                    reviewed_pairs.add((cust["customer_id"], p["product_id"]))
                    mu = 4.0 + quality[p["product_id"]]
                    rating = max(1, min(5, round(random.gauss(mu, 0.9))))
                    rev_id += 1
                    text = None if random.random() < 0.3 else random.choice(review_texts[rating])
                    reviews.append(dict(review_id=rev_id, product_id=p["product_id"],
                                        customer_id=cust["customer_id"], rating=rating,
                                        review_date=rdate, review_text=text))

        if channel == "In-Store" or subtotal >= 100:
            ship_cost = Decimal("0.00")
        else:
            ship_cost = random.choice([Decimal("4.99"), Decimal("7.99"), Decimal("9.99")])

        ship_city, ship_country = cust["city"], cust["country"]
        if channel != "In-Store" and random.random() < 0.08:
            ship_city = random.choice(locations[cust["country"]])[0]

        orders.append(dict(order_id=oid, customer_id=cust["customer_id"], employee_id=emp,
                           order_date=day, shipped_date=shipped, status=status, channel=channel,
                           shipping_city=ship_city, shipping_country=ship_country,
                           shipping_cost=ship_cost, discount_code=code))

        # payments (none for cancelled orders)
        if status != "Cancelled":
            total = subtotal + ship_cost
            if channel == "In-Store":
                method = random.choices(["Cash", "Credit Card", "Debit Card"], [30, 45, 25])[0]
            else:
                method = random.choices(["Credit Card", "PayPal", "Debit Card"], [50, 25, 25])[0]
            pdate = day + timedelta(days=1 if (method == "PayPal" and random.random() < 0.3) else 0)
            if total > 40 and random.random() < 0.10:
                gift = min(random.choice([Decimal("25.00"), Decimal("50.00")]), total - Decimal("10.00"))
                pay_id += 1
                payments.append(dict(payment_id=pay_id, order_id=oid, payment_date=day,
                                     payment_method="Gift Card", amount=gift))
                pay_id += 1
                payments.append(dict(payment_id=pay_id, order_id=oid, payment_date=pdate,
                                     payment_method=method, amount=total - gift))
            else:
                pay_id += 1
                payments.append(dict(payment_id=pay_id, order_id=oid, payment_date=pdate,
                                     payment_method=method, amount=total))
    day += timedelta(days=1)

reviews.sort(key=lambda r: (r["review_date"], r["review_id"]))
for i, r in enumerate(reviews, start=1):
    r["review_id"] = i

# ---------------------------------------------------------------------------
# write CSV files
# ---------------------------------------------------------------------------
tables = [
    ("categories", ["category_id", "category_name", "description"],
     [dict(zip(["category_id", "category_name", "description"], c)) for c in categories]),
    ("suppliers", ["supplier_id", "supplier_name", "contact_email", "country", "city"],
     [dict(zip(["supplier_id", "supplier_name", "contact_email", "country", "city"], s)) for s in suppliers]),
    ("products", list(products[0].keys()), products),
    ("customers", list(customers[0].keys()), customers),
    ("employees", list(emp_rows[0].keys()), emp_rows),
    ("orders", list(orders[0].keys()), orders),
    ("order_items", list(items[0].keys()), items),
    ("payments", list(payments[0].keys()), payments),
    ("reviews", list(reviews[0].keys()), reviews),
]

os.makedirs(CSV_DIR, exist_ok=True)


def csv_val(v):
    if v is None:
        return ""
    if isinstance(v, bool):
        return "true" if v else "false"
    return str(v)


for name, cols, rows in tables:
    with open(os.path.join(CSV_DIR, f"{name}.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(cols)
        for r in rows:
            w.writerow([csv_val(r[c]) for c in cols])

# ---------------------------------------------------------------------------
# write the one-file setup script (schema + INSERTs)
# ---------------------------------------------------------------------------


def sql_val(v):
    if v is None:
        return "NULL"
    if isinstance(v, bool):
        return "TRUE" if v else "FALSE"
    if isinstance(v, (int, Decimal)):
        return str(v)
    if isinstance(v, date):
        return f"'{v.isoformat()}'"
    return "'" + str(v).replace("'", "''") + "'"


with open(SCHEMA_FILE, encoding="utf-8") as f:
    schema_sql = f.read()

with open(SETUP_FILE, "w", encoding="utf-8") as f:
    f.write("-- =============================================================================\n")
    f.write("-- Meridian Market — One-file database setup (schema + data)\n")
    f.write("-- Dialect : PostgreSQL 13+\n")
    f.write("-- AUTO-GENERATED by scripts/generate_dataset.py — do not edit by hand.\n")
    f.write("--\n")
    f.write("-- Usage:\n")
    f.write("--   createdb meridian_market\n")
    f.write("--   psql -d meridian_market -f setup/database_setup.sql\n")
    f.write("-- =============================================================================\n\n")
    f.write("SET client_min_messages = WARNING;\n\n")
    f.write("BEGIN;\n\n")
    # strip the header comment block of schema.sql, keep the DDL
    f.write(schema_sql[schema_sql.index("DROP TABLE"):])
    f.write("\n")
    for name, cols, rows in tables:
        f.write(f"\n-- {name}: {len(rows)} rows\n")
        for start in range(0, len(rows), 500):
            chunk = rows[start:start + 500]
            f.write(f"INSERT INTO {name} ({', '.join(cols)}) VALUES\n")
            f.write(",\n".join("    (" + ", ".join(sql_val(r[c]) for c in cols) + ")" for r in chunk))
            f.write(";\n")
    f.write("\nCOMMIT;\n\n")
    f.write("ANALYZE;\n\n")
    f.write("-- Quick check: row counts per table\n")
    f.write(" UNION ALL\n".join(f"SELECT '{n}' AS table_name, COUNT(*) AS row_count FROM {n}" for n, _, _ in tables))
    f.write(";\n")

for name, _, rows in tables:
    print(f"{name:12s} {len(rows):6d} rows")

import json
from datetime import datetime, timezone

# Sample inventory (mirrors the LAMP app's labdb.equipment table)
EQUIPMENT = [
    {"name": "Dell Latitude 5450",        "category": "Laptop",     "status": "checked_out"},
    {"name": "MacBook Pro 14",            "category": "Laptop",     "status": "available"},
    {"name": "Epson PowerLite Projector", "category": "Projector",  "status": "checked_out"},
    {"name": "Logitech C920 Webcam",      "category": "Peripheral", "status": "available"},
    {"name": "TI-84 Plus CE Calculator",  "category": "Calculator", "status": "available"},
    {"name": "Raspberry Pi 5 Kit",        "category": "Dev Board",  "status": "available"},
]

def lambda_handler(event, context):
    total = len(EQUIPMENT)
    out = sum(1 for e in EQUIPMENT if e["status"] == "checked_out")
    by_category = {}
    for e in EQUIPMENT:
        by_category[e["category"]] = by_category.get(e["category"], 0) + 1
    body = {
        "total": total,
        "checked_out": out,
        "available": total - out,
        "utilization_percent": round(100 * out / total, 1),
        "by_category": by_category,
        "generated_at": datetime.now(timezone.utc).isoformat(),
    }
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json", "Access-Control-Allow-Origin": "*"},
        "body": json.dumps(body),
    }

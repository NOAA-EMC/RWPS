import urllib.request
import xml.etree.ElementTree as ET
import numpy as np

# Fetch live NDBC active stations XML
url = "https://www.ndbc.noaa.gov/activestations.xml"
xml_data = urllib.request.urlopen(url).read()
root = ET.fromstring(xml_data)

# Optional: Set bounding box for your unstructured mesh (set to None for global)
# Example: US East Coast & Gulf of Mexico
LON_MIN, LON_MAX = None, None  # e.g., -98.0, -60.0
LAT_MIN, LAT_MAX = None, None  # e.g., 18.0, 46.0

USE_RWPS_COORD=True
with open("ndbc_points.inp", "w") as f:
#    f.write("$ Type 2 : Point output (NDBC Stations)\n")
#    f.write("  20260101 000000   3600  20260105 000000\n")
    count = 0
    for stn in root.findall("station"):
        stn_id = stn.get("id").upper()
        lat = float(stn.get("lat"))
        lon = float(stn.get("lon"))
        if USE_RWPS_COORD:
            if lon >90.:
                lon=lon-360.

        # Filter to stations reporting meteorological/wave data (met='y')
        if stn.get("met") != "y":
            continue
        if stn.get("type") == "fixed":
            continue
        if stn.get("type") == "oilrig":
            continue

        # Apply optional bounding box filter
        if LON_MIN is not None and not (LON_MIN <= lon <= LON_MAX):
            continue
        if LAT_MIN is not None and not (LAT_MIN <= lat <= LAT_MAX):
            continue

        # Convert lon to 0..360 if your .msh uses 0..360 instead of -180..180:
        # lon = lon % 360.0

        f.write(f"  {lon:9.4f}  {lat:8.4f}  '{stn_id}'\n")
        count += 1

#    f.write("     0.0000    0.0000  'STOPSTRING'\n")

print(f"Wrote {count} NDBC stations to ndbc_points.inp")

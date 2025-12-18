#!/usr/bin/env bash

# gdal_translate \
#     -of COG \
#     -co COMPRESS=DEFLATE \
#     -co PREDICTOR=2 \
#     -co OVERVIEWS=IGNORE_EXISTING \
#     "PG:host=POSTGRES_HOST=postgis.reto-ucu.net port=50003 user=postgis password=p0stg1sp4ssw0rd dbname=postgres table=soil_health_rasters mode=2" \
#     ./ndvi_test.tif

set -e

# --- CONFIGURATION ---
# Since this is NDVI (Scientific Data: -1.0 to 1.0), we must scale it 
# to visual colors (0-255) for standard PNG tiles.
# If we don't scale, Float data usually turns into a black/blank map.
SCALE_OPTS="-scale -1 1 0 255 -ot Byte"

echo "Step 1: Convert TIFF to Tiled MBTiles..."
# We use GDAL to chop the raster into tiles.
# -of MBTiles: The bridge format (SQLite based).
gdal_translate \
    -of MBTiles \
    $SCALE_OPTS \
    ./ndvi_test.tif \
    ./temp_tiled.mbtiles

echo "Step 2: Generate Zoom Levels (Pyramids)..."
# MBTiles needs explicit instructions to create zoomed-out views.
# This makes the map fast at low zoom levels.
gdaladdo -r average ./temp_tiled.mbtiles 2 4 8 16 32

echo "Step 3: Convert to PMTiles..."
# Now the tool will work because the input is a valid database.
pmtiles convert ./temp_tiled.mbtiles ./soil_health.pmtiles

# Cleanup
rm ./temp_tiled.mbtiles
echo "Success! Created soil_health.pmtiles"

#!/bin/bash

echo "Generating connection config from environment..."
envsubst < /opt/geoserver/data_dir/coverages/ndvi_mosaic/connect.xml.template > /opt/geoserver/data_dir/coverages/ndvi_mosaic/connect.xml

echo "Config ready. GeoServer is starting..."

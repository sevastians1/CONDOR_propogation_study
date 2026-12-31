% 1. Find cells containing RSSI measurements
[r, c, counts] = find(D.tileData.Signal_count);

idx = sub2ind(size(D.tileData.Signal_count), r, c);

% 2. Extract RSSI coordinates and values
rssi_easting = X(idx);
rssi_northing = Y(idx);
rssi_values = full(D.tileData.Signal_strength_avg(idx));

% 3. Normalize RSSI from -120 to 0 dBm
brightness = (rssi_values + 120) / 120;
brightness = max(0, min(1, brightness));

% 4. Convert RSSI to RGB colors
cmap = hot(256);
rssiRGB = cmap(round(brightness * 255) + 1, :);

% 5. Overlay onto existing terrain axes
hold(ax, 'on');

hRSSI = scatter(ax, rssi_easting, rssi_northing, ...
    12, rssiRGB, 'filled');

% 6. Configure clickable data tips
hRSSI.DataTipTemplate.DataTipRows = [
    dataTipTextRow('Easting', 'XData')
    dataTipTextRow('Northing', 'YData')
    dataTipTextRow('RSSI (dBm)', rssi_values, '%.2f')
    dataTipTextRow('Signal Count', counts)
    ];

hold(ax, 'off');

datacursormode(fig, 'on');
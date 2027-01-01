%% 1. Normalize RSSI from -120 to 0 dBm

brightness = (renderRegion.rssiAverage + 120) / 120;
brightness = max(0, min(1, brightness));

%% 2. Convert RSSI to RGB colors

cmap = hot(256);
rssiRGB = cmap(round(brightness * 255) + 1, :);

%% 3. Overlay onto existing terrain axes

hold(ax, 'on');

hRSSI = scatter(ax, renderRegion.rssiEasting, ...
    renderRegion.rssiNorthing, 12, rssiRGB, 'filled');

%% 4. Configure clickable data tips

hRSSI.DataTipTemplate.DataTipRows = [
    dataTipTextRow('Easting', 'XData')
    dataTipTextRow('Northing', 'YData')
    dataTipTextRow('RSSI (dBm)', renderRegion.rssiAverage, '%.2f')
    dataTipTextRow('Signal Count', renderRegion.rssiCount)
    ];

hold(ax, 'off');

datacursormode(fig, 'on');
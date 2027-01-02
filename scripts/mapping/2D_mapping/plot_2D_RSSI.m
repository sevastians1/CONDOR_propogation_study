%% Overlay RSSI measurements



% 1. Load processed RSSI data
D = load(rssiPath, 'rssiData');
rssiData = D.rssiData;

% 2. Filter measurements within rendered boundaries
bounds = renderRegion.tileBounds;

valid = rssiData.Easting  >= bounds(1) & ...
        rssiData.Easting  <= bounds(2) & ...
        rssiData.Northing >= bounds(3) & ...
        rssiData.Northing <= bounds(4);

rssiEasting  = rssiData.Easting(valid);
rssiNorthing = rssiData.Northing(valid);
rssiAverage  = rssiData.Average(valid);
rssiCount    = rssiData.Count(valid);

% 3. Normalize RSSI from -120 to 0 dBm
brightness = (rssiAverage + 120) / 120;
brightness = max(0, min(1, brightness));

% 4. Convert RSSI to RGB colors
cmap = hot(256);
rssiRGB = cmap(round(brightness * 255) + 1, :);

% 5. Overlay RSSI onto terrain
hold(ax, 'on');

hRSSI = scatter(ax, rssiEasting, rssiNorthing, ...
    12, rssiRGB, 'filled');

% 6. Configure clickable data tips
hRSSI.DataTipTemplate.DataTipRows = [
    dataTipTextRow('Easting', 'XData')
    dataTipTextRow('Northing', 'YData')
    dataTipTextRow('RSSI (dBm)', rssiAverage, '%.2f')
    dataTipTextRow('Signal Count', rssiCount)
    ];

hold(ax, 'off');

datacursormode(fig, 'on');

clear D rssiData;
clear rssiEasting rssiNorthing rssiAverage rssiCount;
clear brightness cmap rssiRGB valid bounds;
%% 1. Load study markers
markerPath = fullfile(studyFolder, "markers.csv");

if isfile(markerPath)
    markerData = readtable(markerPath, 'TextType', 'string');
    markerBounds = renderRegion.tileBounds;

    %% 2. Overlay markers on the existing terrain axes
    markerHoldState = ishold(ax);
    hold(ax, 'on');

    for markerIdx = 1:height(markerData)

        % Convert geographic coordinates to projected coordinates
        [markerEasting, markerNorthing] = latlon2USNG( ...
            markerData.Latitude(markerIdx), markerData.Longitude(markerIdx));

        % Skip markers outside the rendering region
        if ~(markerEasting >= markerBounds(1) && ...
                markerEasting <  markerBounds(2) && ...
                markerNorthing >= markerBounds(3) && ...
                markerNorthing <  markerBounds(4))
            continue;
        end

        % Select marker appearance based on its type
        switch lower(strtrim(markerData.Type(markerIdx)))
            case "transmitter"
                markerShape = 'p';
                markerColor = [0.10, 0.75, 1.00];
            case "candidate"
                markerShape = 'd';
                markerColor = [0.75, 0.35, 0.90];
            otherwise
                markerShape = 'o';
                markerColor = [1, 1, 1];
        end

        % Plot marker
        hMarker = scatter(ax, markerEasting, markerNorthing, ...
            130, markerColor, markerShape, 'filled', ...
            'MarkerEdgeColor', 'k', 'LineWidth', 1);

        % Add name label
        text(ax, markerEasting+5, markerNorthing, ...
            "  " + markerData.Name(markerIdx), ...
            'FontSize', 6, ...
            'Color', 'w', ...
            'VerticalAlignment', 'middle', ...
            'Interpreter', 'none', ...
            'Clipping', 'on');

        % Configure clickable marker information
        hMarker.DataTipTemplate.DataTipRows = [ ...
            dataTipTextRow('Name', markerData.Name(markerIdx)), ...
            dataTipTextRow('Type', markerData.Type(markerIdx)), ...
            dataTipTextRow('Latitude', markerData.Latitude(markerIdx)), ...
            dataTipTextRow('Longitude', markerData.Longitude(markerIdx)), ...
            dataTipTextRow('Description', markerData.Description(markerIdx))];
    end

    if ~markerHoldState
        hold(ax, 'off');
    end
else
    fprintf('No markers.csv found for the selected study.\n');
end

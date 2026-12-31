figure(1)
% Capture current camera settings
target = camtarget;
position = campos;
orientation = camup;
angle = camva;

% Capture axis limits and color scale
xl = xlim;
yl = ylim;
zl = zlim;
cl = clim;

%Adjust all 3 figures persepctive and zoom
for k = 1:5
    figure(k);

    xlim(xl);
    ylim(yl);
    zlim(zl);
    clim(cl);

    camtarget(target);
    campos(position);
    camup(orientation);
    camva(angle);
end
%
for k = 1:5
    figure(k);
    zlim('auto');
end
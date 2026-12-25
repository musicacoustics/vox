function voxvortexplot(vortices, radius, spacing, glotarea)
%VOXVORTEXPLOT  Draw the vortices above the glottis ("Vortex generation")
%   VOXVORTEXPLOT(VORTICES, RADIUS, SPACING, GLOTAREA) shows the section of
%   the vocal tract (stairs only) and every vortex as a vertical line with
%   its diameter: the darker, the more noise; dotted if it is dissolved. The
%   objects are drawn once and then only moved: 4 objects instead of one per
%   vortex, which were deleted and drawn again for every sample (#77).
%
%   See also noisesig, voxdrawdue.

global Hndl %#ok<GVMIS> handles of all VOX windows
if ~(isfield(Hndl, 'noisefig') && ishghandle(Hndl.noisefig) && ishghandle(Hndl.noisefigplot))
    Hndl.noisefig = figure('visible','on','NumberTitle','off', ...
        'Name','Vortex generation','Units','Pixels',...
        'Position',[660 260 250 330]);
    set(Hndl.noisefig,'MenuBar', 'none');
    Hndl.noisefigplot = axes('Parent', Hndl.noisefig);
    ax = Hndl.noisefigplot;
    xlabel(ax, 'Distance from glottis [mm]');
    ylabel(ax, 'Vocal tract section [mm]');
    colors = get(ax, 'ColorOrder');
    Hndl.noiseobj.upper   = line(ax, NaN, NaN, 'Color', colors(1, :));
    Hndl.noiseobj.lower   = line(ax, NaN, NaN, 'Color', colors(2, :));
    Hndl.noiseobj.alive   = patch('Parent', ax, 'FaceColor', 'none', 'EdgeColor', 'flat');
    Hndl.noiseobj.dead    = patch('Parent', ax, 'FaceColor', 'none', 'EdgeColor', 'flat', ...
        'LineStyle', ':');
    axis(ax, [-5 30 -5 5])
end

if isscalar(spacing)   % stairs
    y0 = sqrt(glotarea/pi);
    x  = (0:length(radius)-1)*spacing*1000;
    [xs, ys] = stairs([-spacing*1000 x], [y0; radius(1:length(x))]*1000);
    voxsetchanged(Hndl.noiseobj.upper, 'XData', xs(:)', 'YData', ys(:)');
    voxsetchanged(Hndl.noiseobj.lower, 'XData', xs(:)', 'YData', -ys(:)');
end

maxnoise = 0.1;
bgcolor  = 0.15;
gray = min(1, bgcolor + abs([vortices.newnoise]/maxnoise));   % 1: black
[~, isdark] = voxcolor('fg', Hndl.noisefigplot);
if ~isdark             % strong vortices bright on a dark background
    gray = 1 - gray;
end
dead = [vortices.velocity] == 0;
verticals(Hndl.noiseobj.alive, vortices(~dead), gray(~dead));
verticals(Hndl.noiseobj.dead,  vortices(dead),  gray(dead));
voxwaitbar('show');    % with the next update of the progress bar
end

function verticals(h, vortices, gray)
% one patch with an edge per vortex
n = numel(vortices);
if n == 0
    voxsetchanged(h, 'Vertices', nan(2, 2), 'Faces', [1 2], 'FaceVertexCData', zeros(2, 3));
    return
end
x = [vortices.position]*1000;
d = [vortices.diameter]*1000/2;
set(h, 'Vertices', [x(:) -d(:); x(:) d(:)], 'Faces', [(1:n)' (n+1:2*n)'], ...
    'FaceVertexCData', repmat(gray(:), 2, 3));
end

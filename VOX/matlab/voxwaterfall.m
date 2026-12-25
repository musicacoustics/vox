function voxwaterfall(action, t, y, maxstep, note)
%VOXWATERFALL  Waterfall plot of the vocal tract during the calculation
%   VOXWATERFALL('start', N, TMAX, MAXSTEP, NOTE) before a calculation of N
%   samples that ends at the time TMAX [ms]; at most MAXSTEP samples (inf:
%   no limit) are calculated between two pictures. NOTE: true for an impulse
%   response (Tract Calc), stands at the time axis.
%
%   VOXWATERFALL('shape', SHAPE) after 'start', and again when the shape
%   changes during the calculation: the equivalent area function (SHAPE of
%   voxtractshape) stands on the left as a vertical contour, glottis at the
%   bottom. Its steps have the same height as the curves between which the
%   reflections arise (#87). Without a shape the plot has no contour.
%
%   VOXWATERFALL(K, T, Y) after the calculation of sample K: T contains the
%   times [ms] and Y the pressures [Pa] (one row per position in the tract)
%   up to sample K or longer. Every step draws only the new piece of the
%   curves. (Before #77 the whole plot was deleted and drawn again for every
%   sample, which took longer and longer.) The time axis first shows 1/8 of
%   the duration. When the curves reach its end, the plot is compressed to
%   the left half within some steps and goes on in the right half, until the
%   axis shows the whole duration.
%   Both parts are normalized separately: the current one on the right to
%   its own maximum, everything before the last compression on the left to
%   the maximum of all samples so far. A vertical line separates them, and
%   each part has its own axis; the number at its upper end is the pressure
%   [Pa] of the full height. The colour is the sound pressure level (largest
%   pressure within the last millisecond, 60 dB range) on the same scale for
%   both parts, see the colour bar. The next call of voxwaitbar shows the
%   step; Break and Quit are handled there.
%
%   VOXWATERFALL('end', T, Y) after the calculation: all samples in one
%   part. (MATLAB's waterfall draws every curve as one polygon; this took
%   2 s for 1800 and 13 s for 8800 samples.)
%
%   VOXWATERFALL('show', OPENIT) shows the vowel selected in the main window
%   in the same window: its area function and, if it has been calculated
%   already, the pressures as after 'end'. OPENIT false: only if the window is
%   open, without making it the current one, so that the keys still go to the
%   main window (#87).
%
%   See also voctract, ctim2, combicalc, voxtractshape, voxwaitbar.

global Hndl %#ok<GVMIS> handles of all VOX windows
% ntotal, tend, limit   samples in total, end time, limit of the step
% hold                  samples within 1 ms (level)
% drawn, first          last sample drawn, first sample of the right part
% goal, shown           end of the time axis: aim and shown
% scale, pieces, label  right part: pressure of the height 1, patches, text
% border, left          vertical line, text of the left part
% peak                  largest pressure so far
% shape, contour        shape of the tract: now and as drawn
% final                 pressures of the plot after a calculation
persistent w

if strcmp(action, 'start')
    w = struct('ntotal', t, 'tend', y, 'limit', inf, 'hold', max(1, round(t/y)), ...
        'drawn', 0, 'first', 1, 'goal', y/8, 'shown', y/8, 'scale', 0, ...
        'pieces', [], 'label', [], 'border', [], 'left', [], 'peak', 0, 'note', '', ...
        'shape', [], 'contour', [], 'final', []);
    if nargin > 3
        w.limit = maxstep;
    end
    if nargin > 4
        w.note = impulsenote(note);
    end
    return
elseif strcmp(action, 'shape')
    w.shape = t;
    return
end

isopen = isfield(Hndl, 'voctractfig') && ishghandle(Hndl.voctractfig) ...
    && ishghandle(Hndl.voctractfigplot);

if strcmp(action, 'show')
    openit = t;
    if ~isopen && ~openit
        return
    end
    [data, y, shape] = selected;
    if ~isopen || ~isfield(w, 'final') || ~isequal(w.final, y) || ~isequal(w.contour, shape)
        current = get(0, 'CurrentFigure');
        if ~isopen
            openwindow;
        end
        if isempty(y)
            voxwaterfall('start', 1, 1);
            voxwaterfall('shape', shape);
            emptyplot(shape);
            w.contour = shape;
        else
            t = (1:size(y, 2))*1000/data.Fs;   % data.out.t is in s or ms
            voxwaterfall('start', numel(t), t(end), inf, ~isfield(data.out, 'out_vf_voc_vek'));
            voxwaterfall('shape', shape);
            voxwaterfall('end', t, y);
        end
        set(0, 'CurrentFigure', current);
    end
    if openit
        figure(Hndl.voctractfig);
    end
    return
end

if strcmp(action, 'end')
    if isopen && ~isempty(t)
        ax = emptyaxes(w, size(y, 1));
        w.contour = w.shape;
        w.final   = y;
        n  = numel(t);
        w.peak = max(max(abs(y)));
        history(ax, t, y, n, w.peak, w.hold, 2000);
        set(ax, 'XLim', [0 max(t(n), eps)]);
        pressureaxis(ax, w.peak);
        colorrange(ax, w.peak);
        w.label = parttext(ax, t(1), y, w.peak, 'max.');
    end
    return
end

k = action;
if k - w.drawn < min(w.limit, max(1, round(w.ntotal*w.goal/w.tend/120)))
    return   % about 120 steps from the left to the right end of the axis
end
if ~isopen
    openwindow;
    w.drawn = 0;
end

compress = false;
while w.goal < w.tend && t(k) >= 0.98*w.goal
    w.goal   = min(w.tend, 2*w.goal);
    compress = true;
end
if w.drawn == 0   % empty axes (new, or with the plot of the last calculation)
    figure(Hndl.voctractfig);   % to the front, once per calculation
    ax = emptyaxes(w, size(y, 1));
    w.contour = w.shape;
    w.shown = w.goal;
    set(ax, 'XLim', [0 w.shown]);
    [w.label, w.border, w.left] = deal([]);
    w.peak = 0;
    w = newpart(w, 1);
elseif compress   % all samples so far, normalized to their maximum
    ax = Hndl.voctractfigplot;
    delete(findobj(ax, 'Type', 'patch'));
    history(ax, t, y, w.drawn, w.peak, w.hold, 300);
    pressureaxis(ax, w.peak);
    if isempty(w.border)
        w.left   = parttext(ax, t(1), y, w.peak, 'so far: max.');
        bottomtop = get(ax, 'YLim');   % line in front of all curves
        w.border = line(ax, [0 0 0], bottomtop([1 1 2]), [-1 1 1], ...
            'Color', get(ax, 'XColor'), 'LineWidth', 1.5);
    end
    set(w.left, 'String', leveltext('so far: max.', w.peak));
    set(w.border, 'XData', t(w.drawn)*[1 1 1]);
    set(w.label, 'Position', textposition(t(w.drawn), y));
    w = newpart(w, w.drawn);
else
    ax = Hndl.voctractfigplot;
    if w.shown < w.goal   % 8 steps for the factor 2
        w.shown = min(w.goal, w.shown*2^(1/8));
        set(ax, 'XLim', [0 w.shown]);
    end
end

if ~isequal(w.contour, w.shape)   % control file or batch mode
    contour(ax, w.shape, size(y, 1));
    w.contour = w.shape;
end

% current part: draw it again only if a new maximum does not fit any more
peak = max(max(abs(y(:, max(1, w.drawn):k))));
if peak > w.peak
    w.peak = peak;
    colorrange(ax, peak);
end
if peak > w.scale
    w.scale = 1.1*peak;
    delete(w.pieces);
    w.pieces = piece(ax, t, y, w.first:k, w.scale, w.hold);
    if isempty(w.label)
        w.label = parttext(ax, t(w.first), y, peak, 'now: max.');
    else
        set(w.label, 'String', leveltext('now: max.', peak));
    end
    rightaxis(ax, w.scale);
    if w.first == 1   % nothing on the left yet: the same axis on both sides
        pressureaxis(ax, w.scale);
    end
else
    w.pieces(end+1) = piece(ax, t, y, max(1, w.drawn):k, w.scale, w.hold);
end
w.drawn = k;
voxwaitbar('show');
end

function openwindow
% the only window of this plot
global Hndl %#ok<GVMIS> handles of all VOX windows
Hndl.voctractfig = figure('visible','on','NumberTitle','off', ...
    'Name','Wave propagation in the vocal tract','Units','normalized',...
    'Position',[.5 .05 .5 .4]);
set(Hndl.voctractfig,'MenuBar', 'none');
Hndl.voctractfigplot = axes('Parent', Hndl.voctractfig);
end

function [data, y, shape] = selected
% Result of the vowel selected in the main window: pressures Y along the tract
% (empty if it has not been calculated yet) and SHAPE of the tract.
global Hndl SD_NAMES %#ok<GVMIS> handles and names of the result files
data = get(Hndl.figureNumber, 'UserData');
if any(get(Hndl.INPUT, 'Value') == [1 3])   % fold signal, convolution: the
    % pressures are those of Tract Calc (the main window has another rate)
    file = voxoutdir([strrep(SD_NAMES(2, :), ' ', '') '.mat']);
    if isfile(file)
        S = load(file);
        if isfield(S, 'data')
            data = S.data;
        end
    elseif isfield(data, 'out')
        data = rmfield(data, 'out');
    end
end
y = [];
if isfield(data, 'out') && isfield(data.out, 'h')
    y = data.out.h;
    if isfield(data.out, 'out_vf_voc_vek') && ~isequal(y(end, :), reshape(data.y, 1, []))
        y = [];   % combi results of older versions contain the pressures of an
    end           % earlier Tract Calc; the last row is the signal at the mouth
end
shape = [];
if ~isempty(y) && isfield(data.out, 'shape')
    shape = data.out.shape;
elseif isfield(data, 'radius')   % no result, or one of an older version
    if get(Hndl.TractCalcMode, 'Value') ~= 2
        shape = voxtractshape(data.radius, data.spacing);
    elseif ~isempty(y) && isfield(data, 'tubes')
        shape = voxtractshape(data.tubes);
    else   % as areas3('tubecalc') before the calculation
        radius = areaintpol(data.radius, data.properties.maxsegments, data.properties.maxdevlimit);
        shape  = voxtractshape(radiusconvert(data.radius, data.spacing, radius));
    end
end
end

function emptyplot(shape)
% only the area function: this vowel has no result yet
global Hndl %#ok<GVMIS> handles of all VOX windows
rows = 1;
if ~isempty(shape)
    rows = size(shape.tubes, 1) + 1;
end
ax = emptyaxes(struct('shape', shape, 'note', ''), rows);
delete(getappdata(Hndl.voctractfig, 'levelbar'));
set(ax, 'XTick', [], 'ZTick', []);
zlabel(ax, '');
text(ax, 0.5, 0.5, 'Not calculated yet', 'Units', 'normalized', ...
    'HorizontalAlignment', 'center', 'Tag', 'noresult');
end

function str = impulsenote(isimpulse)
% addition to the name of the time axis for the impulse response
str = '';
if isimpulse
    str = ' after an impulse of 1 Pa (94 dB SPL) at the glottis';
end
end

function w = newpart(w, first)
% the right part starts at the sample FIRST with its own scale
w.first  = first;
w.scale  = 0;
w.pieces = gobjects(1, 0);
end

function ax = emptyaxes(w, rows)
% axes without curves, with the names of the axes and the colour scale
global Hndl %#ok<GVMIS> handles of all VOX windows
% The window keeps the handles of its parts. (findobj over the whole window
% crashed MATLAB R2026a twice in the test of this plot, #87.)
for part = {'pressureright', 'levelbar', 'areafunction'}
    delete(getappdata(Hndl.voctractfig, part{1}));
    setappdata(Hndl.voctractfig, part{1}, []);
end
ax = Hndl.voctractfigplot;
cla(ax, 'reset');
pos = [0.1 0.16 0.68 0.74];
if fits(w.shape, rows)   % space for the area function on the left
    pos = [0.27 0.16 0.51 0.74];
end
set(ax, 'Position', pos, 'ZLim', [-1 1]);
view(ax, 0, 85)
if rows <= 12   % tubes: no fractions of a position
    set(ax, 'YTick', 1:rows);
end
map = parula(256);
colormap(ax, map(1:225, :));   % without the bright yellow
% in this view xlabel and ylabel would lie on the numbers of the axes
text(ax, 0.5, -0.15, ['Time [ms]' w.note], 'Units', 'normalized', ...
    'HorizontalAlignment', 'center');
text(ax, 1.06, 0.55, 'Position in the tract (1: glottis)', 'Units', 'normalized', ...
    'HorizontalAlignment', 'center', 'Rotation', 90);
zlabel(ax, 'p [Pa]', 'Rotation', 0, 'HorizontalAlignment', 'right');
bar = colorbar(ax, 'Position', [0.92 0.16 0.015 0.74]);
set(ax, 'Position', pos);
ylabel(bar, 'Sound pressure level L [dB SPL]');
setappdata(Hndl.voctractfig, 'levelbar', bar);
contour(ax, w.shape, rows);
end

function ok = fits(shape, rows)
% true if the shape belongs to the curves: one curve per section and the mouth
ok = ~isempty(shape) && size(shape.tubes, 1) + 1 == rows;
end

function contour(ax, shape, rows)
% The equivalent area function on the left of the curves, area to the right.
% Section i reaches from i to i + 1 (curves at the ends of the tubes) or from
% i - 0.5 to i + 0.5 (curves in the cylinders); its height is that of the
% zero lines of these curves in view(0,85). Ticks: distance from the glottis.
if ~fits(shape, rows)
    return
end
n    = rows - 1;
r    = shape.tubes(:, 2:3)';
part = (0:0.125:1)';                       % along a cone
area = 1e4*pi*(r(1, :) + part*(r(2, :) - r(1, :))).^2;   % [cm^2]
ends = (1:n+1) - 0.5*shape.centre;         % heights of the ends of the sections
high = ends(1:n) + part;
dist = 100*[0; cumsum(shape.tubes(:, 1))]';   % their distances from the glottis [cm]
h = getappdata(get(ax, 'Parent'), 'areafunction');
if isempty(h)
    pos  = get(ax, 'Position');
    unit = pos(4)/(cosd(85) + sind(85));
    set(ax, 'YLim', [1 - 0.5*shape.centre, rows + 0.5*shape.centre]);
    h = axes('Parent', get(ax, 'Parent'), 'Tag', 'areafunction', ...
        'Position', [0.075, pos(2) + unit*cosd(85)/2, 0.13, unit*sind(85)], ...
        'YLim', get(ax, 'YLim'), 'TickDir', 'out', 'Box', 'off', ...
        'Color', 'none', 'FontSize', get(ax, 'FontSize'));
    line = get(h, 'XColor');
    patch('Parent', h, 'EdgeColor', line, 'LineWidth', 1, ...
        'FaceColor', 0.8*get(ax, 'Color') + 0.2*line);
    xlabel(h, 'Area [cm^2]');
    ylabel(h, 'Distance from the glottis [cm]');
    setappdata(get(ax, 'Parent'), 'areafunction', h);
end
if rows <= 12   % tubes: all ends
    ticks = dist;
else
    ticks = 0:2:dist(end);
end
set(h, 'YTick', interp1(dist, ends, ticks), 'YTickLabel', compose('%.3g', ticks), ...
    'XLim', [0, 1.05*max(area(:))]);
set(findobj(h, 'Type', 'patch'), 'XData', [0; area(:); 0], ...
    'YData', [ends(1); high(:); ends(end)]);
end

function L = spl(p)
% sound pressure level [dB], reference 20 uPa
L = 20*log10(max(abs(p), 1e-9)/20e-6);
end

function colorrange(ax, peak)
set(ax, 'CLim', spl(peak) + [-60 0]);
end

function pressureaxis(ax, scale)
% axis on the left: only its upper end has a number, the pressure SCALE
set(ax, 'ZTick', 1, 'ZTickLabel', sprintf('%.3g', scale));
end

function rightaxis(ax, scale)
% The same axis for the right part. The axes have only one of them (left), so
% this one is drawn by narrow axes beside the numbers of the positions, as
% high as the left one is in view(0,85).
h = getappdata(get(ax, 'Parent'), 'pressureright');
if isempty(h)
    pos = get(ax, 'Position');
    h = axes('Parent', get(ax, 'Parent'), 'Tag', 'pressureright', ...
        'Position', [pos(1)+1.06*pos(3), pos(2), 0.001, pos(4)*cosd(85)/(cosd(85)+sind(85))], ...
        'YAxisLocation', 'right', 'XTick', [], 'YLim', [-1 1], 'YTick', 1, ...
        'TickDir', 'out', 'Color', 'none', 'FontSize', get(ax, 'FontSize'));
    setappdata(get(ax, 'Parent'), 'pressureright', h);
end
set(h, 'YTickLabel', sprintf('%.3g Pa', scale));
end

function h = parttext(ax, x, y, peak, name)
% text above the part that starts at the time x
pos = textposition(x, y);
h = text(ax, pos(1), pos(2), pos(3), leveltext(name, peak), ...
    'VerticalAlignment', 'bottom', 'Clipping', 'off');
end

function pos = textposition(x, y)
rows = size(y, 1);
pos  = [x, rows + 0.03*(rows - 1), 1];
end

function str = leveltext(name, peak)
str = sprintf('%s %.1f dB SPL', name, spl(peak));
end

function history(ax, t, y, n, peak, hold, maxcols)
% Samples 1 to N of all curves; pressure PEAK has the height 1. At most
% MAXCOLS columns: each shows the largest pressure of its block of samples, so
% that short impulses stay visible. Curtains of quadrilaterals and separate
% curves are drawn much faster than long polygons as in PIECE.
rows = size(y, 1);
m    = ceil(n/maxcols);
cols = ceil(n/m);
p    = reshape(y(:, min(n, 1:m*cols)), rows, m, cols);
high = max(p, [], 2);
low  = min(p, [], 2);
high(-low > high) = low(-low > high);
p    = reshape(high, rows, cols)';
L    = spl(movmax(abs(p), [ceil(hold/m)-1, 0], 1));
p    = p/max(peak, realmin);
X    = reshape(t(1 + round((0:cols-1)*(n-1)/max(1, cols-1))), [], 1)*ones(1, rows);
Y    = ones(cols, 1)*(1:rows);
corner  = reshape(1:cols*rows, cols, rows);
topleft = reshape(corner(1:end-1, :), [], 1);
patch('Parent', ax, 'Vertices', [X(:) Y(:) p(:)-0.01; X(:) Y(:) -ones(cols*rows, 1)], ...
    'Faces', [topleft, topleft+1, topleft+1+cols*rows, topleft+cols*rows], ...
    'FaceColor', get(ax, 'Color'), 'EdgeColor', 'none');
gap = nan(1, rows);
patch('Parent', ax, 'XData', [X; gap], 'YData', [Y; gap], 'ZData', [p; gap], ...
    'CData', [L; gap], 'FaceColor', 'none', 'EdgeColor', 'flat');
end

function h = piece(ax, t, y, k, scale, hold)
% Samples k of all curves as one patch, one column per curve with a curtain
% down to -1; pressure SCALE has the height 1. An edge has the colour of its
% first corner; NaN hides the curtain's edges.
rows = size(y, 1);
p    = y(:, k)'/max(scale, realmin);
from = max(1, k(1) - hold + 1);   % level: with the samples of the last ms
L    = spl(movmax(abs(y(:, from:k(end))), [hold-1, 0], 2))';
L    = L(k - from + 1, :);
low  = -ones(1, rows);
h = patch('Parent', ax, 'XData', reshape(t(k([1 1:end end])), [], 1)*ones(1, rows), ...
    'YData', ones(numel(k)+2, 1)*(1:rows), 'ZData', [low; p; low], ...
    'CData', [nan(1, rows); L(1:end-1, :); nan(2, rows)], ...
    'EdgeColor', 'flat', 'FaceColor', get(ax, 'Color'));
end

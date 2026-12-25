function voxwaterfall(action, t, y, maxstep)
%VOXWATERFALL  Waterfall plot of the vocal tract during the calculation
%   VOXWATERFALL('start', N, TMAX, MAXSTEP) before a calculation of N
%   samples that ends at the time TMAX; at most MAXSTEP samples (default:
%   no limit) are calculated between two pictures.
%
%   VOXWATERFALL(K, T, Y) after the calculation of sample K: T contains the
%   times and Y the pressures (one row per position in the tract) up to
%   sample K or longer. Every step draws only the new piece of the curves.
%   (Before #77 the whole plot was deleted and drawn again for every sample,
%   which took longer and longer.) The time axis first shows 1/8 of the
%   duration. When the curves reach its end, the plot is compressed to the
%   left half within some steps and goes on in the right half, until the
%   axis shows the whole duration.
%   Both parts are normalized separately: the current one on the right to
%   its own maximum, everything before the last compression on the left to
%   the maximum of all samples so far. A vertical line separates them, the
%   maxima stand above the plot, and each part has its own pressure axis, at
%   the left and at the right edge. The next call of voxwaitbar shows the
%   step; Break and Quit are handled there.
%
%   VOXWATERFALL('end', T, Y) after the calculation: plot of all samples
%   with the MATLAB function waterfall, not normalized, as before #77.
%
%   See also voctract, ctim2, combicalc, voxwaitbar.

global Hndl %#ok<GVMIS> handles of all VOX windows
% ntotal, tend, limit   samples in total, end time, limit of the step
% drawn, first          last sample drawn, first sample of the right part
% goal, shown           end of the time axis: aim and shown
% scale, pieces, label  right part: pressure of the height 1, patches, text
persistent w

if strcmp(action, 'start')
    w = struct('ntotal', t, 'tend', y, 'limit', inf, 'drawn', 0, 'first', 1, ...
        'goal', y/8, 'shown', y/8, 'scale', 0, 'pieces', [], 'label', []);
    if nargin > 3
        w.limit = maxstep;
    end
    return
end

isopen = isfield(Hndl, 'voctractfig') && ishghandle(Hndl.voctractfig) ...
    && ishghandle(Hndl.voctractfigplot);

if strcmp(action, 'end')
    if isopen
        delete(findobj(Hndl.voctractfig, 'Tag', 'pressureright'));
        waterfall(Hndl.voctractfigplot, t, 1:size(y, 1), y);
        view(Hndl.voctractfigplot, 0, 85)
        grid(Hndl.voctractfigplot, 'off')
    end
    return
end

k = action;
if k - w.drawn < min(w.limit, max(1, round(w.ntotal*w.goal/w.tend/120)))
    return   % about 120 steps from the left to the right end of the axis
end
if ~isopen
    Hndl.voctractfig = figure('visible','on','NumberTitle','off', ...
        'Name','Wave propagation in the vocal tract','Units','normalized',...
        'Position',[.5 .05 .5 .4]);
    set(Hndl.voctractfig,'MenuBar', 'none');
    Hndl.voctractfigplot = axes('Parent', Hndl.voctractfig);
    w.drawn = 0;
end
ax = Hndl.voctractfigplot;

compress = false;
while w.goal < w.tend && t(k) >= 0.98*w.goal
    w.goal   = min(w.tend, 2*w.goal);
    compress = true;
end
if w.drawn == 0   % empty axes (new, or with the plot of the last calculation)
    cla(ax, 'reset');
    delete(findobj(Hndl.voctractfig, 'Tag', 'pressureright'));
    set(ax, 'ZLim', [-1 1], 'CLim', [-1 1]);
    view(ax, 0, 85)
    w.shown = w.goal;
    set(ax, 'XLim', [0 w.shown]);
    w = newpart(w, ax, t, y, 1);
elseif compress   % all samples so far: one patch, normalized to their maximum
    delete(findobj(ax, 'Type', 'patch'));
    delete(findobj(ax, 'Type', 'text'));
    delete(findobj(ax, 'Type', 'line'));
    peak = max(max(abs(y(:, 1:w.drawn))));
    piece(ax, t, y, unique(round(linspace(1, w.drawn, min(w.drawn, 600)))), peak);
    maxtext(ax, t(1), y, sprintf('so far: max. %.3g', peak));
    set(ax, 'ZTick', [-1 1], 'ZTickLabel', compose('%.3g', peak*[-1 1]));
    bottomtop = get(ax, 'YLim');   % line in front of all curves
    line(ax, t(w.drawn)*[1 1 1], bottomtop([1 1 2]), [-1 1 1], ...
        'Color', get(ax, 'XColor'), 'LineWidth', 1.5);
    w = newpart(w, ax, t, y, w.drawn);
end
if w.shown < w.goal   % 8 steps for the factor 2
    w.shown = min(w.goal, w.shown*2^(1/8));
    set(ax, 'XLim', [0 w.shown]);
end

% current part: draw it again only if a new maximum does not fit any more
peak = max(max(abs(y(:, max(1, w.drawn):k))));
if peak > w.scale
    w.scale = 1.1*peak;
    delete(w.pieces);
    w.pieces = piece(ax, t, y, w.first:k, w.scale);
    set(w.label, 'String', sprintf('now: max. %.3g', peak));
    rightaxis(ax, w.scale);
    if w.first == 1   % nothing on the left yet: the same axis on both sides
        set(ax, 'ZTick', [-1 1], 'ZTickLabel', compose('%.3g', w.scale*[-1 1]));
    end
else
    w.pieces(end+1) = piece(ax, t, y, max(1, w.drawn):k, w.scale);
end
w.drawn = k;
voxwaitbar('show');
end

function w = newpart(w, ax, t, y, first)
% the right part starts at the sample FIRST with its own scale
w.first  = first;
w.scale  = 0;
w.pieces = gobjects(1, 0);
w.label  = maxtext(ax, t(first), y, '');
end

function rightaxis(ax, scale)
% Pressure axis of the right part: SCALE has the height 1. The axes have only
% one pressure axis (left), so this one is drawn by narrow axes beside the
% numbers of the positions, as high as the left one is in view(0,85).
h = findobj(get(ax, 'Parent'), 'Tag', 'pressureright');
if isempty(h)
    pos = get(ax, 'Position');
    h = axes('Parent', get(ax, 'Parent'), 'Tag', 'pressureright', ...
        'Position', [pos(1)+1.05*pos(3), pos(2), 0.001, pos(4)*cosd(85)/(cosd(85)+sind(85))], ...
        'YAxisLocation', 'right', 'XTick', [], 'YLim', [-1 1], 'YTick', [-1 1], ...
        'TickDir', 'out', 'Color', 'none', 'FontSize', get(ax, 'FontSize'));
end
set(h, 'YTickLabel', compose('%.3g', scale*[-1 1]));
end

function h = maxtext(ax, x, y, str)
% text above the plot at the time x
h = text(ax, x, size(y, 1) + 1, 1, str, 'VerticalAlignment', 'bottom', 'Clipping', 'off');
end

function h = piece(ax, t, y, k, scale)
% Samples k of all curves as one patch, one column per curve with a curtain
% down to -1, as waterfall draws them; pressure SCALE has the height 1. An
% edge has the colour of its first corner; NaN hides the curtain's edges.
rows = size(y, 1);
p    = y(:, k)'/max(scale, realmin);
low  = -ones(1, rows);
h = patch('Parent', ax, 'XData', reshape(t(k([1 1:end end])), [], 1)*ones(1, rows), ...
    'YData', ones(numel(k)+2, 1)*(1:rows), 'ZData', [low; p; low], ...
    'CData', [nan(1, rows); p(1:end-1, :); nan(2, rows)], ...
    'EdgeColor', 'flat', 'FaceColor', get(ax, 'Color'));
end

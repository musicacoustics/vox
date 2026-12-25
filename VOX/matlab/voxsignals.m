function voxsignals(curves, axeslist, time, values, width, final)
%VOXSIGNALS  Update the curves in "Sound pressure during calculation"
%   VOXSIGNALS(CURVES, AXESLIST, TIME, VALUES, WIDTH) draws the signals
%   during the calculation: CURVES is a cell array with the lines of every
%   axes in AXESLIST, VALUES one with a matrix for each of them (one row per
%   line), TIME [ms] belongs to the columns, WIDTH [ms] is the length of the
%   time axis. The curves run from the left to the right end of the axis;
%   there the axis moves on by half of its length. Its limits are not changed
%   for every picture, because drawing 9 axes with their numbers takes 4
%   times as long as drawing the curves in them (#77). The pressure or force
%   axis is adjusted when a value does not fit any more or when the range of
%   the values has grown by half (signals that start with zeros or with very
%   small values).
%
%   VOXSIGNALS(..., true) after the calculation: the lines get all samples,
%   the axis shows the last WIDTH ms, automatic limits (as before #77).
%
%   See also voxdrawdue, siggi, combicalc.

n = numel(time);
if nargin > 5 && final
    for a = 1:numel(axeslist)
        for k = 1:numel(curves{a})
            set(curves{a}(k), 'XData', time, 'YData', values{a}(k, :));
        end
        set(axeslist(a), 'XLim', time(n) + [-width 0], 'YLimMode', 'auto');
    end
    return
end

for a = 1:numel(axeslist)
    ax     = axeslist(a);
    limits = get(ax, 'XLim');
    if limits(1) < 0 || time(n) > limits(2)   % first picture, or at the end
        limits = max(0, time(n) - width/2) + [0 width];
        set(ax, 'XLim', limits);
    end
    from = max(1, find(time >= limits(1), 1) - 1);
    low  = min(values{a}, [], 2);
    high = max(values{a}, [], 2);
    x = time(from:n);
    y = values{a}(:, from:n);
    if from > 1   % only the visible samples, and before them (hidden) the
        x = [x([1 1]), x];     %#ok<AGROW> extreme values of the whole
        y = [low, high, y];    %#ok<AGROW> signal for the automatic limits
    end
    for k = 1:numel(curves{a})
        set(curves{a}(k), 'XData', x, 'YData', y(k, :));
    end
    limits = get(ax, 'YLim');
    range  = max(high) - min(low);
    fitted = getappdata(ax, 'voxrange');   % range for which the limits were set
    if strcmp(get(ax, 'YLimMode'), 'auto') || isempty(fitted) || range > 1.5*fitted ...
            || min(low) < limits(1) || max(high) > limits(2)
        set(ax, 'YLimMode', 'auto');
        set(ax, 'YLim', get(ax, 'YLim'));
        setappdata(ax, 'voxrange', range);
    end
end
voxwaitbar('show');   % with the next update of the progress bar
end

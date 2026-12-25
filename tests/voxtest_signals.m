function voxtest_signals(voxdir)
%VOXTEST_SIGNALS  Windows "Sound pressure during calculation" and "Vortex generation"
%   voxtest_signals(voxdir) works in voxdir (a copy of VOX/matlab):
%   1. voxsignals alone, with signals that start with zeros, are very small
%      or grow: the curves contain the visible samples, no value is outside
%      the axes and the signal fills at least a quarter of their height;
%      after the calculation all samples, last WIDTH ms visible
%   2. voxvortexplot alone: one edge per vortex with its position, diameter
%      and grey value, dissolved ones dotted, section of the tract
%   3. Fold Calc and Combi in VOX with GRON: same results as without, the
%      curves contain all samples after the calculation (also after Break)
%   Run it hidden (see runvoxtests).

global TMAX GRON Hndl Fs %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, signal and vortex windows in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;

% 1. signals
n = 1200;  time = (1:n)/22.05;
values = {[zeros(1, 100), 1e-4*sin((1:n-100)/20)], ...
    [1000*(1 - exp(-(1:n)/50)); zeros(1, n)], 5e-7*(1:n).*sin((1:n)/30)};
f = figure;  ax = gobjects(1, 3);  curves = cell(1, 3);
for a = 1:3
    ax(a) = subplot(3, 1, a);
    curves{a} = plot(time(1), values{a}(:, 1));
    set(ax(a), 'XLim', time(1) + [-10 0]);
end
fits = true;  complete = true;  moves = 0;  xl = [0 0];
for k = 6:5:n
    voxsignals(curves, ax, time(1:k), cellfun(@(v) v(:, 1:k), values, 'UniformOutput', false), 10);
    moves = moves + ~isequal(xl, xlim(ax(1)));
    xl = xlim(ax(1));
    for a = 1:3
        v = values{a}(:, 1:k);  yl = ylim(ax(a));
        fits = fits && min(v(:)) >= yl(1) && max(v(:)) <= yl(2) ...
            && (max(v(:)) == min(v(:)) || max(v(:)) - min(v(:)) > 0.25*diff(yl));
        seen = find(time(1:k) >= xl(1));
        y = get(curves{a}(1), 'YData');
        complete = complete && time(k) <= xl(2) && isequal(y(end-numel(seen)+1:end), v(1, seen));
    end
end
check('signals: all values inside the axes, at least a quarter of their height', fits);
check(sprintf('signals: visible samples complete, axis moved %d times in %d pictures', moves, numel(6:5:n)), ...
    complete && moves <= 11);
voxsignals(curves, ax, time, values, 10, true);
check('signals: all samples after the calculation, last 10 ms visible', ...
    isequal(get(curves{2}(1), 'YData'), values{2}(1, :)) && isequal(get(curves{2}(1), 'XData'), time) ...
    && isequal(xlim(ax(2)), time(n) + [-10 0]));
close(f);

% 2. vortices
Hndl = struct();
v = struct('diameter', {2e-3, 3e-3, 1e-3}, 'position', {1e-3, 5e-3, 9e-3}, ...
    'velocity', {4, 3, 0}, 'segment', {1, 2, 3}, 'newnoise', {0, 0.05, 1});
radius = [4; 5; 6]*1e-3;
voxvortexplot(v, radius, 4e-3, pi*1e-6);
voxvortexplot(v([1 2 3]), radius, 4e-3, pi*1e-6);    % update of the objects
o = Hndl.noiseobj;
[~, isdark] = voxcolor('fg', Hndl.noisefigplot);
gray = 1 - [0.15; 0.65];
if isdark, gray = 1 - gray; end
c = get(o.alive, 'FaceVertexCData');
check('vortices: 2 alive (position, diameter, grey value), 1 dissolved, dotted', ...
    norm(get(o.alive, 'Vertices') - [1 -1; 5 -1.5; 1 1; 5 1.5]) < 1e-9 ...
    && isequal(get(o.alive, 'Faces'), [1 3; 2 4]) && norm(c(1:2, 1) - gray) < 1e-9 ...
    && norm(get(o.dead, 'Vertices') - [9 -0.5; 9 0.5]) < 1e-9 && strcmp(get(o.dead, 'LineStyle'), ':'));
check('vortices: section of the tract from the glottis on', ...
    norm(get(o.upper, 'YData') - [1 1 4 4 5 5 6]) < 1e-9 ...
    && isequal(get(o.lower, 'YData'), -get(o.upper, 'YData')));
close(Hndl.noisefig);

% 3. in VOX
vox;
set(Hndl.surfs, 'value', 0);
compare('Fold Calc', 'foldcalc');
set(Hndl.noise, 'value', 1);   % vortices, only in combi (Fold Calc shows a dummy result with them)
vox('noise');
compare('Combi', 'combicalc');
check('Combi: window with the vortices', isfield(Hndl, 'noisefig') && ishghandle(Hndl.noisefig));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS signals and vortices: curves, axes, same results with and without GRON, Break\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function compare(label, action)
        off = calculate(0, 10, action, false);
        on  = calculate(1, 10, action, false);
        check(sprintf('%s: %d samples, same result with and without GRON', label, numel(on.y)), ...
            isequaln(on.y, off.y));
        checkcurve(label, action, on);
        on = calculate(1, 2000, action, true);
        check(sprintf('%s: Break after %d samples', label, numel(on.y)), numel(on.y) < 2*Fs);
        checkcurve([label ', Break'], action, on);
    end

    function checkcurve(label, action, d)
        curve  = get(Hndl.infofig.sig2(1), 'YData');
        signal = d.y;
        if strcmp(action, 'combicalc')
            signal = d.out.out_vf_voc_vek;
        end
        check(sprintf('%s: curve with all %d samples', label, numel(signal)), isequaln(curve(:), signal(:)));
    end

    function d = calculate(gron, ms, action, stop)
        GRON = gron;
        set(Hndl.gron, 'value', gron);
        TMAX = ms;
        set(Hndl.DurationStr, 'string', num2str(ms));
        vox('refreshDuration', 'strsli');
        if stop
            timerobj = timer('StartDelay', 3, 'TimerFcn', @(~, ~) vox('break'));
            cleanup = onCleanup(@() delete(timerobj));
            start(timerobj);
        end
        rng(1);   % noise
        evalc('vox(action)');
        d = get(Hndl.figureNumber, 'UserData');
    end

    function check(label, ok)
        if ok
            fprintf('%-100s ok\n', label);
        else
            fprintf('%-100s FAILED\n', label);
            nfail = nfail + 1;
        end
    end
end

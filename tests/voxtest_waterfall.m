function voxtest_waterfall(voxdir)
%VOXTEST_WATERFALL  Waterfall plot during the tract calculation (#77)
%   voxtest_waterfall(voxdir) works in voxdir (a copy of VOX/matlab):
%   1. voxwaterfall alone, with decaying signals: at the end of the
%      calculation the part on the right contains every sample since the last
%      compression, the part on the left everything before it, each
%      normalized to its own maximum; line between them, axes with the
%      pressures, colour = level; new window if it has been closed
%   2. Tract Calc and Combi, each with stairs and with tubes: same result
%      with and without the plot; the plot after the calculation shows all
%      samples (also after Break) and takes less than 2 s
%      The area function on the left (#87): every section at the height of its
%      curves, with the shape of the calculation, also when it changes
%   3. only one window: the last result and the next calculation use the same
%      one, "no graphs" closes it
%   Run it hidden (see runvoxtests).

global TMAX Hndl GRONT %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, waterfall plot in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;

% 1. the function alone
Hndl = struct();
n = 1600;  rows = 12;
t = (1:n)/80;                                       % 20 ms
y = sin((1:n)/9 + (1:rows)'/3).*exp(-(1:n)/200);
y(4, 25) = 3;                                       % single high sample
voxwaterfall('start', n, t(end));
for k = 1:n
    voxwaterfall(k, t(1:k), y(:, 1:k));
    if k == 1000
        close(Hndl.voctractfig);
    end
end
ax = Hndl.voctractfigplot;
border = get(findobj(ax, 'Type', 'line'), 'XData');
check('new window after closing it: no line, everything in one part', isempty(border));
close(Hndl.voctractfig);

voxwaterfall('start', n, t(end));
for k = 1:n
    voxwaterfall(k, t, y);
end
ax = Hndl.voctractfigplot;
border = get(findobj(ax, 'Type', 'line'), 'XData');
first  = find(t == border(1));
check(sprintf('compressed to the left half: line at %.2f of 20 ms, axis up to %.4g ms', border(1), max(xlim(ax))), ...
    abs(border(1) - 10) < 0.5 && isequal(xlim(ax), [0 t(end)]));

p = findobj(ax, 'Type', 'patch', 'EdgeColor', 'flat');
left = arrayfun(@(h) isequal(get(h, 'FaceColor'), 'none'), p);
z = get(p(left), 'ZData');  z = z(1:end-1, :);
check(sprintf('left: %d columns, maximum of every position normalized to %.3g', size(z, 1), max(abs(y(:)))), ...
    sum(left) == 1 && max(abs(max(abs(z), [], 1)' - max(abs(y(:, 1:first)), [], 2)/max(abs(y(:))))) < 1e-12);

right = zeros(rows, n);
for h = p(~left)'
    x = get(h, 'XData');  z = get(h, 'ZData');
    [~, i] = ismember(x(2:end-1, 1), t);
    right(:, i) = z(2:end-1, :)';
end
last  = find(any(right, 1), 1, 'last');
right = right(:, first:last);  part = y(:, first:last);
scale = max(abs(part(:)))/max(abs(right(:)));
check(sprintf('right: samples %d to %d, maximum at %.2f of the height', first, last, max(abs(right(:)))), ...
    last > n - 20 && max(abs(right(:) - part(:)/scale)) < 1e-12 && max(abs(right(:))) > 0.9 && max(abs(right(:))) <= 1);

axisright = findobj(Hndl.voctractfig, 'Tag', 'pressureright');
spl = @(p) 20*log10(abs(p)/20e-6);
labels = [sscanf(char(get(ax, 'ZTickLabel')), '%f'), sscanf(char(get(axisright, 'YTickLabel')), '%f Pa')];
check(sprintf('axes: upper end left %.3g Pa, right %.3g Pa, colours up to %.1f dB SPL', labels, max(clim(ax))), ...
    isequal(get(ax, 'ZTick'), 1) && isequal(get(axisright, 'YTick'), 1) ...
    && all(abs(labels./[max(abs(y(:))), scale] - 1) < 0.006) ...
    && norm(clim(ax) - (spl(max(abs(y(:)))) + [-60 0])) < 1e-9);
L = get(p(left), 'CData');  L = L(1:end-1, :);
check('left: colour = level of the largest pressure so far or before', all(max(L, [], 1)' - ...
    spl(max(abs(y(:, 1:first)), [], 2)) < 1e-9) && max(L(:)) == spl(max(abs(y(:)))));
voxwaterfall('end', t, y);
checkend('function alone', t, y);
check('without a shape: no area function', isempty(contourpatch));

% area function that changes during the calculation: contour as before the
% change and after it, one axes; a shape that does not fit is not drawn
r = 0.005 + 0.001*(1:rows-1)';
voxwaterfall('start', n, t(end));
for k = 1:n
    if k == 1 || k == 800
        voxwaterfall('shape', voxtractshape(r*(1 + (k > 1)), 0.01));
    end
    voxwaterfall(k, t, y);
    if k == 700
        before = max(get(contourpatch, 'XData'));
    end
end
after = max(get(contourpatch, 'XData'));
check(sprintf('radius doubled during the calculation: largest area %.2f, then %.2f cm^2', before, after), ...
    isscalar(contourpatch) && abs(before - 1e4*pi*r(end)^2) < 1e-9 && abs(after - 4*before) < 1e-9);
voxwaterfall('shape', voxtractshape(r(1:3), 0.01));
voxwaterfall('end', t, y);
check('shape with another number of sections: not drawn', isempty(contourpatch));
close(Hndl.voctractfig);

% 2. in VOX
vox;
set(Hndl.surfs, 'value', 0);
compare('Tract Calc, stairs', 1, 'tractcalc');
compare('Tract Calc, tubes', 2, 'tractcalc');
compare('Combi, tubes', 2, 'combicalc');
compare('Combi, stairs', 1, 'combicalc');

% 3. one window: with the last result (still from Break), then calculation
set(Hndl.gront, 'value', 1);
vox('gront');
check('no graphs: no window', isempty(waterfallwindows));
set(Hndl.gront, 'value', 2);
vox('gront');
before = waterfallwindows;
d = get(Hndl.figureNumber, 'UserData');
checkcontour('switched on with the last result', d);
checkend('switched on with the last result', (1:size(d.out.h, 2))*1000/d.Fs, d.out.h);
TMAX = 5;
set(Hndl.DurationStr, 'string', '5');
vox('refreshDuration', 'strsli');
evalc('vox(''tractcalc'')');
check('one window for the last result and the next calculation', ...
    isscalar(before) && isequal(before, waterfallwindows));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS waterfall: normalized parts, axes in Pa, colours in dB SPL, same results, area function, final plot, Break, one window\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function compare(label, mode, action)
        set(Hndl.TractCalcMode, 'value', mode);
        vox('tractcalcmode');
        off = calculate(0, 10, action, false);
        on  = calculate(1, 10, action, false);
        check(sprintf('%s: %d samples, same result with and without waterfall', label, numel(on.y)), ...
            isequaln(on.y, off.y) && isequaln(on.out.h, off.out.h));
        check(sprintf('%s: pressures of this calculation, last row = signal at the mouth', label), ...
            isequal(on.out.h(end, :), reshape(on.y, 1, [])));
        inms = 1 + 999*(mode == 1 || strcmp(action, 'combicalc'));   % out.t in s
        checkend(label, inms*on.out.t, on.out.h);
        checkcontour(label, on);
        on = calculate(1, 2000, action, true);
        checkend(sprintf('%s, Break after %d samples', label, size(on.out.h, 2)), inms*on.out.t, on.out.h);
    end

    function d = calculate(gront, ms, action, stop)
        d = get(Hndl.figureNumber, 'UserData');
        if isfield(d, 'out')   % vox('gront') would show the last result
            set(Hndl.figureNumber, 'UserData', rmfield(d, 'out'));
        end
        set(Hndl.gront, 'value', gront + 1);
        vox('gront');
        TMAX = ms;
        set(Hndl.DurationStr, 'string', num2str(ms));
        vox('refreshDuration', 'strsli');
        if stop
            timerobj = voxbreaktimer;
            cleanup = onCleanup(@() delete(timerobj));
        end
        evalc('vox(action)');
        d = get(Hndl.figureNumber, 'UserData');
        if GRONT ~= gront
            error('voxtest_waterfall:gront', 'waterfall not switched to %d', gront);
        end
    end

    function checkend(label, tt, yy)
        % curtain and curves, every curve with its largest pressure
        q  = findobj(Hndl.voctractfigplot, 'Type', 'patch', 'EdgeColor', 'flat');
        zz = get(q, 'ZData');  xx = get(q, 'XData');
        n1 = min(size(yy, 2), ceil(size(yy, 2)/ceil(size(yy, 2)/2000)));
        ok = isscalar(q) && isequal(size(zz), [n1 + 1, size(yy, 1)]) ...
            && isempty(findobj(Hndl.voctractfig, 'Tag', 'pressureright')) ...
            && isempty(findobj(Hndl.voctractfigplot, 'Type', 'line'));
        ok = ok && max(abs(max(abs(zz), [], 1)' - max(abs(yy), [], 2)/max(abs(yy(:))))) < 1e-12 ...
            && max(xlim(Hndl.voctractfigplot)) >= max(xx(:, 1));
        if ok && n1 == size(yy, 2)
            ok = max(max(abs(zz(1:end-1, :)' - yy/max(abs(yy(:)))))) < 1e-12;
        end
        q = [];   % up to three times: another program may use the computer
        while numel(q) < 3 && ~any(q < 2)
            drawnow;   % pending pictures do not count
            started = tic;
            voxwaterfall('end', tt, yy);
            drawnow;
            q(end+1) = toc(started); %#ok<AGROW>
        end
        check(sprintf('%s: final plot of %d samples, drawn in%s s', label, numel(tt), sprintf(' %.1f', q)), ok && any(q < 2));
    end

    function p = contourpatch
        p = findobj(findobj(Hndl.voctractfig, 'Tag', 'areafunction'), 'Type', 'patch');
    end

    function checkcontour(label, d)
        % stairs: cylinder i from i - 0.5 to i + 0.5, tubes: tube i from i to
        % i + 1; areas and distances of the shape used in the calculation
        q = contourpatch;
        ok = isscalar(q) && isfield(d.out, 'shape') ...
            && d.out.shape.centre == (get(Hndl.TractCalcMode, 'value') == 1);
        nsec = 0;
        if ok
            nsec = size(d.out.h, 1) - 1;
            if get(Hndl.TractCalcMode, 'value') == 2
                tubes = d.tubes;
            else
                tubes = [d.spacing*ones(nsec, 1), d.radius(:), d.radius(:)];
            end
            h  = get(q, 'Parent');
            xx = reshape(q.XData(2:end-1), [], nsec);
            hh = reshape(q.YData(2:end-1), [], nsec);
            zz = get(h, 'Position');
            ww = get(Hndl.voctractfigplot, 'Position');
            low = (1:nsec) - 0.5*d.out.shape.centre;
            ok = max(abs(xx(1, :)' - 1e4*pi*tubes(:, 2).^2)) < 1e-9 ...
                && max(abs(xx(end, :)' - 1e4*pi*tubes(:, 3).^2)) < 1e-9 ...
                && max(abs(hh(1, :) - low)) < 1e-9 && max(abs(hh(end, :) - low - 1)) < 1e-9 ...
                && isequal(get(h, 'YLim'), get(Hndl.voctractfigplot, 'YLim')) ...
                && zz(1) + zz(3) < ww(1) - 0.03 ...
                && abs(str2double(h.YTickLabel{end}) - 100*interp1(low([1:end end]) + [zeros(1, nsec) 1], ...
                [0; cumsum(tubes(:, 1))], h.YTick(end))) < 0.05;
        end
        check(sprintf('%s: area function beside the curves, %d sections', label, nsec), ok);
    end

    function h = waterfallwindows
        h = findall(0, 'Type', 'figure');
        h = h(contains(get(h, {'Name'}), {'Waterfall', 'Wave propagation'}));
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

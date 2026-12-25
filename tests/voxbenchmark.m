function T = voxbenchmark(voxdir, which, outfile)
%VOXBENCHMARK  Calculation times of VOX, for the comparison of two versions
%   T = voxbenchmark(voxdir) starts VOX in voxdir (a copy of VOX/matlab, see
%   runvoxtests: VOX writes into its own folder) and measures the time from
%   the call of the action to its end, including the display of the result:
%      fold200, fold400   Fold Calc 200 and 400 ms without mass display
%      combi200           Combi (stairs) 200 ms without mass display
%      tract20            Tract Calc (stairs) 20 ms
%   T = voxbenchmark(voxdir, {'combi200'}) measures only some of these runs.
%   Compare two versions with the same number of other processes running,
%   best side by side: hidden figures also load the processor.
%   T = voxbenchmark(voxdir, 'graphics') measures Fold Calc 20 ms with the
%   mass display; run this one in a MATLAB with visible windows, hidden
%   windows are drawn at another speed.
%   T = voxbenchmark(voxdir, 'profile') profiles Fold Calc and Combi (50 ms)
%   and lists the functions with the largest self time.
%   voxbenchmark(voxdir, which, outfile) also saves T in outfile.
%
%   Every run is preceded by a short one (5 ms), so that loading the
%   functions is not measured. This is no pass/fail test.
%
%   See also runvoxtests, voxtest_regression.

global TMAX GRONF Hndl %#ok<GVMIS> VOX is driven through its globals
if nargin < 2 || isempty(which)
    which = 'times';
end
old = cd(voxdir);
back = onCleanup(@() cd(old));
names = {};
if iscell(which)    % some of the runs of 'times'
    names = which;
    which = 'times';
end
fprintf('MATLAB %s, %s in %s\n', version, strjoin([{which}, names]), voxdir);
vox;
T = struct();
switch which
    case 'times'
        graphics(0);
        runs = {'fold200', 200, 'foldcalc'; 'fold400', 400, 'foldcalc'; ...
            'combi200', 200, 'combicalc'; 'tract20', 20, 'tractcalc'};
        if ~isempty(names)
            runs = runs(ismember(runs(:,1), names), :);
        end
    case 'graphics'
        graphics(1);
        runs = {'foldgfx20', 20, 'foldcalc'};
    case 'profile'
        graphics(0);
        runs = {'foldprof50', 50, 'foldcalc'; 'combiprof50', 50, 'combicalc'};
end
for k = 1:size(runs, 1)
    calculate(5, runs{k,3});    % warm up
    if strcmp(which, 'profile')
        profile('on');
    end
    T.(runs{k,1}) = calculate(runs{k,2}, runs{k,3});
    if strcmp(which, 'profile')
        p = profile('info');
        profile('off');
        listprofile(runs{k,1}, p);
    end
    fprintf('TIME %-12s %8.2f s\n', runs{k,1}, T.(runs{k,1}));
end
vox('closevox');
if nargin > 2
    save(outfile, 'T');
end

    function graphics(on)
        GRONF = on;
        set(Hndl.gronf, 'value', on);
    end

    function s = calculate(ms, action)
        TMAX = ms;
        set(Hndl.DurationStr, 'string', num2str(ms));
        vox('refreshDuration', 'strsli');
        t0 = tic;
        evalc('vox(action)');   % the f0 messages of external_forces are not shown
        drawnow;
        s = toc(t0);
    end
end

function listprofile(name, p)
% functions with the largest self time
f = p.FunctionTable;
self = arrayfun(@(x) x.TotalTime - sum([x.Children.TotalTime]), f);
[self, order] = sort(self, 'descend');
fprintf('PROFILE %s: total %.2f s\n', name, max([f.TotalTime]));
for k = 1:min(18, numel(f))
    fprintf('  %8.3f s self %8.3f s total %8d calls  %s\n', self(k), ...
        f(order(k)).TotalTime, f(order(k)).NumCalls, f(order(k)).FunctionName);
end
end

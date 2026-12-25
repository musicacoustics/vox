function voxtest_regression(voxdir, outfile, groups)
%VOXTEST_REGRESSION  Fixed fold, tract and combi runs for the comparison
%   voxtest_regression(voxdir, outfile) starts VOX in voxdir (a copy of
%   VOX/matlab) with the default settings (vowel /a/, modal register,
%   stairs) and saves y, z and Fs of
%      fold   30 ms   (Fold -> Calc, no graphics)
%      tract  20 ms   (Tract -> Calc, stairs)
%      combi  30 ms   (Combi, stairs)
%   in outfile (struct R), and of short runs with other settings (#77):
%      foldhead, foldfalsett  10 ms, head and falsetto register
%      foldshape1...7         10 ms, rest position Infold.shape 1 to 7 with
%                             different widths at both ends (left 25/200,
%                             right 40/150 micrometres)
%      foldshape3neg          10 ms, shape 3, narrower at the other end
%      foldgfx, foldgfx2      10 ms, 5 ms with the mass display: new window,
%                             existing window
%      foldgron               5 ms with the display of the signals (GRON);
%                             also the plotted lines
%      foldext                20 ms with external force (window open)
%      combifb                20 ms, feedback of folds and tract
%      combifbgfx             5 ms, the same with the mass display
%      tractsteps             1500 steps of tractsig alone: changing area
%                             function and segment length, closed glottis,
%                             noise
%   For the fold runs R also contains figdata (contact forces, impulses,
%   phonovibrogram), for the combi runs figdata of the last sample and
%   the signals in data.out. The first row of figdata.vibro is left out for foldgfx: before
%   #77 it was 0 when the window was created at the start of the run.
%   voxtest_regression(voxdir, outfile, groups) calculates only some of the
%   groups 'basic' (fold, tract, combi), 'registers', 'shapes', 'graphics'
%   (foldgfx, foldgfx2, foldgron), 'coupling' (foldext, combifb,
%   combifbgfx) and 'tractsteps'. The groups are independent: run them at the same time in
%   several processes, each with its own copy of VOX.
%   runvoxtests compares two such files bitwise.
%   Run it hidden (see runvoxtests): VOX opens its windows.

global GRONF Hndl Infold %#ok<GVMIS> VOX is driven through its globals
if nargin < 3
    groups = {'basic', 'registers', 'shapes', 'graphics', 'coupling', 'tractsteps'};
end
fprintf('MATLAB %s, regression runs (%s) in %s\n', version, strjoin(cellstr(groups), ', '), voxdir);
cd(voxdir);
vox;
GRONF = 0;
set(Hndl.gronf, 'value', 0);
set(Hndl.surfs, 'value', 0);   % surfaces of the result: slow, only in foldgfx2
R = struct();
failed = {};
if any(strcmp(groups, 'basic'))
    run1('fold',  30, 'foldcalc');
    run1('tract', 20, 'tractcalc');
    run1('combi', 30, 'combicalc');
end

if any(strcmp(groups, 'registers'))
    % with the default settings of the register: with those of the modal
    % register the folds tear in the falsetto register (strains.m)
    press('head', 1);     foldmod('defaults');  run1('foldhead',    10, 'foldcalc');
    press('falsett', 1);  foldmod('defaults');  run1('foldfalsett', 10, 'foldcalc');
    press('modal', 1);    foldmod('defaults');
end

if any(strcmp(groups, 'shapes'))
    % rest positions, different at both ends and on both sides [micrometres]
    width = {'w0lp', 'w0rp', 'wmaxla', 'wmaxra', 'shape'};
    before = cellfun(@(f) Infold.(f), width, 'UniformOutput', false);
    Infold.w0lp(1) = 25;    Infold.wmaxla(1) = 200;
    Infold.w0rp(1) = 40;    Infold.wmaxra(1) = 150;
    for shape = 1:7
        Infold.shape = shape;
        run1(sprintf('foldshape%d', shape), 10, 'foldcalc');
    end
    Infold.shape = 3;
    Infold.w0lp(1) = 200;   Infold.wmaxla(1) = 25;
    run1('foldshape3neg', 10, 'foldcalc');
    for k = 1:numel(width)
        Infold.(width{k}) = before{k};
    end
end

if any(strcmp(groups, 'graphics'))
    press('gronf', 1);
    run1('foldgfx',  10, 'foldcalc');
    if isfield(R.foldgfx, 'figdata')
        R.foldgfx.figdata.vibro(1,:) = [];
    end
    set(Hndl.surfs, 'value', 1);
    run1('foldgfx2',  5, 'foldcalc');
    set(Hndl.surfs, 'value', 0);
    press('gronf', 0);
    press('gron', 1);
    run1('foldgron',  5, 'foldcalc');
    f = findobj('Type', 'figure', 'Name', 'Sound pressure during calculation');
    lines = findobj(f, 'Type', 'line');
    R.foldgron.x = get(lines, 'XData');
    R.foldgron.lines = get(lines, 'YData');
    close(f);
    press('gron', 0);
end

if any(strcmp(groups, 'coupling'))
    % external force
    press('extforce', 1);
    handles = guihandles(Hndl.efgui);
    set(handles.forceslider, 'Value', get(handles.forceslider, 'Max')/2);
    set(handles.durationslider, 'Value', 0.5);
    run1('foldext', 20, 'foldcalc');
    press('extforce', 0);
    % feedback (Fold Calc switches the one of the tract off)
    press('fold', 1);  press('tract', 1);
    run1('combifb', 20, 'combicalc');
    press('gronf', 1);
    run1('combifbgfx', 5, 'combicalc');
    press('gronf', 0);
end

if any(strcmp(groups, 'tractsteps'))
    R.tractsteps = tractsteps(1500);
    fprintf('%-13s %5d steps, %d not finite, max %.4g\n', 'tractsteps', numel(R.tractsteps.y), ...
        sum(~isfinite(R.tractsteps.y)), max(abs(R.tractsteps.y)));
end

vox('closevox');
save(outfile, 'R');
if isempty(failed)
    fprintf('RESULT PASS %d runs calculated\n', numel(fieldnames(R)));
else
    fprintf('RESULT FAIL %s failed\n', strjoin(failed, ', '));
    exit(1);
end

    function press(name, value)
        set(Hndl.(name), 'value', value);
        vox(name);
    end

    function run1(name, ms, action)
        r = regressionrun(ms, action);
        R.(name) = r;
        if isfield(r, 'error')
            fprintf('%-13s failed: %s\n', name, r.error);
            failed{end+1} = name;
        else
            fprintf('%-13s %5d samples at %d Hz, %d not finite, max %.4g\n', ...
                name, numel(r.y), r.Fs, sum(~isfinite(r.y)), max(abs(r.y)));
        end
    end
end

function r = regressionrun(ms, action)
% one calculation; not nested, because VOX declares its globals itself
global TMAX GRONF Hndl figdata Infold %#ok<GVMIS>
TMAX = ms;      % the same duration on every version: global and field
set(Hndl.DurationStr, 'string', num2str(ms));
vox('refreshDuration', 'strsli');
try
    evalc('vox(action)');   % without the f0 messages of external_forces
    d = get(Hndl.figureNumber, 'UserData');
    r = struct('y', d.y, 'Fs', d.Fs);
    if isfield(d, 'z')
        r.z = d.z;
    end
    if ~strcmp(action, 'tractcalc')
        r.figdata = figdata;
        r.area = Infold.completeareafunction;
        if GRONF == 0 && isfield(r.figdata, 'vibro')
            r.figdata = rmfield(r.figdata, 'vibro');   % of an earlier run
        end
    end
    if strcmp(action, 'combicalc')
        for f = {'out_vf_voc_vek', 'out_vf_trach_vek', 'glotnoise_vek', 'pin_gl_ac_vek'}
            r.out.(f{1}) = d.out.(f{1});   % h, t, segments: of an earlier Tract Calc
        end
    end
catch err
    r = struct('error', sprintf('%s (%s line %d)', err.message, err.stack(1).name, err.stack(1).line));
end
end

function r = tractsteps(nsteps)
% tractsig alone with given input signals; the area function changes every
% 200 steps, the segment length every 500 steps (as with the batch mode, a
% control file or the editor)
global Hndl %#ok<GVMIS>
saved = get(Hndl.figureNumber, 'UserData');
data = saved;
n = numel(saved.radius);
par = [];
r = struct('y', zeros(1, nsteps), 'Fs', 88200, 'pin', zeros(1, nsteps));
for k = 1:nsteps
    if mod(k, 200) == 0
        data.radius = saved.radius.*(1 + 0.2*reshape(sin(k + (1:n)), size(saved.radius)));
    end
    if mod(k, 500) == 0
        data.spacing = saved.spacing*(1 + 0.02*sin(k));
    end
    set(Hndl.figureNumber, 'UserData', data);
    noise = struct('out', 0.1*sin(k*(1:n)'));
    area = max(0, 5e-6*sin(0.03*k));        % [m^2], closed for half of the time
    source = 500*sin(0.05*k) + 100*sin(0.7*k);
    [r.y(k), r.pin(k), par] = tractsig(k, par, area, source, noise);
end
set(Hndl.figureNumber, 'UserData', saved);
end

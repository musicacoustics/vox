function voxtest_tubedefaults(voxdir)
%VOXTEST_TUBEDEFAULTS  Defaults of Tract Calc with tubes (#97)
%   voxtest_tubedefaults(voxdir) works in voxdir (a copy of VOX/matlab):
%   1. 50 ms and 10 segments when Tubes is chosen, in the mode Tract, when the
%      tract editor is opened and with its button Defaults; stairs 20 ms;
%      Combi keeps its duration
%   2. an old result with 2 segments does not change the next calculation
%   3. values typed into the fields apply to the calculation and to other
%      vowels until the next proposal; nonsense in the field is ignored
%   4. ctim2 with at most 10 segments, all vowels: finite, decayed after 50 ms
%   Run it hidden (see runvoxtests).

global TMAX Hndl XI MAXSEGMENTS %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, defaults for tubes in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
vox;
set(Hndl.surfs, 'value', 0);

% 1. and 2. proposals, old result
expect('start (Combi)', 200, 10);
input(2);
expect('Tract with stairs', 20, 10);
model(2);
expect('Tubes chosen', 50, 10);
d = calculate;
check(sprintf('Tract Calc: %.4g ms, %d tubes', 1000*numel(d.y)/d.Fs, size(d.tubes, 1)), ...
    abs(1000*numel(d.y)/d.Fs - 50) < 0.1 && size(d.tubes, 1) > 2 && size(d.tubes, 1) <= 10);
vowel = get(Hndl.VOWEL, 'value');
file = voxoutdir([d.filename '.mat']);
S = load(file);
data = S.data;
data.properties.maxsegments = 2;
save(file, 'data');
choose(vowel + 1);
expect('vowel without a result', 50, 10);
choose(vowel);
expect('vowel with an old result (2 segments)', 50, 10);
again = calculate;
check('calculated again: same as before the old result', isequal(again.y, d.y));
model(1);
expect('Stairs chosen', 20, 10);

% 3. typed values, tract editor
model(2);
set(Hndl.ModTract, 'value', 1);
vox('modtract');
type(5, 30);
expect('typed 5 segments, 30 ms', 30, 5);
d = calculate;
check(sprintf('calculated with the typed values: %.4g ms, %d tubes', 1000*numel(d.y)/d.Fs, size(d.tubes, 1)), ...
    abs(1000*numel(d.y)/d.Fs - 30) < 0.1 && size(d.tubes, 1) <= 5);
expect('after this calculation', 30, 5);
choose(vowel + 1);
expect('other vowel', 30, 5);
type('abc', 30);
expect('nonsense in the field: 5 segments stay', 30, 5);
areas3('defaults');
expect('button Defaults', 50, 10);
type(5, 30);
set(Hndl.ModTract, 'value', 0);
vox('modtract');
set(Hndl.ModTract, 'value', 1);
vox('modtract');
expect('tract editor opened again', 50, 10);
set(Hndl.ModTract, 'value', 0);
vox('modtract');

input(4);
expect('Combi', 200, 10);
model(1);
model(2);
expect('Combi, Tubes chosen: duration of Combi stays', 200, 10);
input(2);
expect('Tract with tubes chosen in the Input menu', 50, 10);
model(1);
input(4);
input(2);
expect('Tract with stairs chosen in the Input menu', 20, 10);

% 4. all vowels
bad = {};
names = get(Hndl.VOWEL, 'string');
for v = 1:size(names, 1)
    [radius, spacing] = areadata(v);
    if numel(radius) < 2
        continue
    end
    [~, y, ~, P] = evalc(['ctim2(radiusconvert(radius, spacing, ' ...
        'areaintpol(radius, voxmaxsegments, 0)), voxduration(2, true), XI, 0, [], 0, [], [], 1)']);
    last = y(end - round(0.002*P.out.Fs):end);
    if ~all(isfinite(y)) || max(abs(last)) > 0.05*max(abs(y))
        bad{end+1} = strtrim(names(v, :)); %#ok<AGROW>
    end
end
check(sprintf('%d vowels with at most 10 segments: finite and decayed after 50 ms %s', size(names, 1), strjoin(bad, ' ')), isempty(bad));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS defaults for tubes: 50 ms, 10 segments, proposed and typed values, all vowels stable\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function model(v)   % 1 stairs, 2 tubes
        set(Hndl.TractCalcMode, 'value', v);
        vox('tractcalcmode');
    end

    function input(v)
        set(Hndl.INPUT, 'value', v);
        vox('inputselect');
    end

    function choose(v)
        set(Hndl.VOWEL, 'value', v);
        vox('refreshPopup');
    end

    function type(segments, ms)
        set(findobj('Tag', 'maxsegments'), 'String', num2str(segments));
        areas3('maxsegments');
        set(Hndl.DurationStr, 'string', num2str(ms));
        vox('refreshDuration', 'string');
    end

    function q = calculate
        evalc('vox(''tractcalc'')');
        q = get(Hndl.figureNumber, 'UserData');
    end

    function expect(label, ms, segments)
        q = get(Hndl.figureNumber, 'UserData');
        shown = [str2double(get(Hndl.DurationStr, 'string')), get(Hndl.Duration, 'value'), TMAX];
        field = findobj('Tag', 'maxsegments');   % only while the editor is open
        n = q.properties.maxsegments;
        if ~isempty(field)
            n = [n, str2double(get(field, 'String'))];
        end
        check(sprintf('%s: %g ms, %d segments', label, shown(1), n(end)), ...
            all(shown == ms) && all(n == segments) && MAXSEGMENTS == segments);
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

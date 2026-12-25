function voxtest_wavevowel(voxdir, parts)
%VOXTEST_WAVEVOWEL  Another vowel while the wave window is open (#87)
%   voxtest_wavevowel(voxdir) works in voxdir (a copy of VOX/matlab): stairs
%   and tubes, displays Tract, Fold, convolution and Combi, results of the
%   vowels 3 and 5, none of vowel 4 (Combi: only of vowel 3). After the choice
%   of a vowel in the main window the window "Wave propagation in the vocal
%   tract" shows at once the area function of this vowel and its curves if
%   there is a result, never those of another vowel. The main window stays the
%   current one, a closed window stays closed.
%   voxtest_wavevowel(voxdir, PARTS) runs only some parts, e.g. at the same
%   time in several copies: 1 stairs, 2 tubes, 3 Combi (default: all).
%   Run it hidden (see runvoxtests).

global TMAX Hndl filename %#ok<GVMIS> VOX is driven through its globals
if nargin < 2
    parts = 1:3;
end
fprintf('MATLAB %s, change of the vowel in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;

vox;
set(Hndl.surfs, 'value', 0);
TMAX = 5;
set(Hndl.DurationStr, 'string', '5');
vox('refreshDuration', 'strsli');
set(Hndl.gront, 'value', 2);
vox('gront');
tractfile = {'out_st', 'out_tt'};
for mode = intersect(1:2, parts)
    set(Hndl.INPUT, 'value', 2);
    set(Hndl.TractCalcMode, 'value', mode);
    vox('tractcalcmode');
    for v = [3 5]
        choose(v);
        evalc('vox(''tractcalc'')');
    end
    checkvowel(sprintf('mode %d, vowel 5 just calculated', mode), tractfile{mode});
    curves = findobj(Hndl.voctractfigplot, 'Type', 'patch');
    vox('input');
    check('same result again: not drawn again', all(ishghandle(curves)));
    choose(4);  checkvowel(sprintf('mode %d, Tract', mode), '');
    choose(3);  checkvowel(sprintf('mode %d, Tract', mode), tractfile{mode});
    set(Hndl.INPUT, 'value', 1);
    vox('input');
    choose(4);  checkvowel(sprintf('mode %d, Fold', mode), '');
    choose(5);  checkvowel(sprintf('mode %d, Fold', mode), tractfile{mode});
    set(Hndl.INPUT, 'value', 3);
    vox('input');
    choose(4);  checkvowel(sprintf('mode %d, convolution', mode), '');
    choose(3);  checkvowel(sprintf('mode %d, convolution', mode), tractfile{mode});
end
if any(parts == 3)
    set(Hndl.TractCalcMode, 'value', 2);
    vox('tractcalcmode');
    set(Hndl.INPUT, 'value', 4);
    choose(3);
    evalc('vox(''combicalc'')');
    checkvowel('Combi just calculated', 'out_ct');
    choose(5);  checkvowel('Combi', '');
    choose(3);  checkvowel('Combi', 'out_ct');
    name = resultfile('out_ct');   % Combi Load: its vowel, until another one is chosen
    [~, filename] = fileparts(name);
    choose(5);  checkvowel('Combi after Combi Load', '');
end

if any(parts == 2)
    set(Hndl.INPUT, 'value', 2);
    choose(5);
    name = resultfile('out_tt');   % as saved before #87
    S = load(name);
    data = S.data;
    data.out = rmfield(data.out, 'shape');
    save(name, 'data');
    choose(4);
    choose(5);  checkvowel('result of an older version', 'out_tt');

    close(Hndl.voctractfig);
    choose(4);
    check('window closed by the user: stays closed', isempty(waterfallwindows));
    vox('gront');
    checkvowel('switched on without a result', '');
    evalc('vox(''tractcalc'')');
    checkvowel('then calculated', 'out_tt');
end
vox('closevox');
if nfail == 0
    fprintf('RESULT PASS wave window follows the vowel: area function, stored result or note, main window stays the current one\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function choose(v)
        % as with the popup menu in the main window
        figure(Hndl.figureNumber);
        set(Hndl.VOWEL, 'value', v);
        vox('refreshPopup');
        check(sprintf('vowel %d: the main window stays the current one', v), ...
            isequal(get(0, 'CurrentFigure'), Hndl.figureNumber));
    end

    function name = resultfile(prefix)
        names = get(Hndl.VOWEL, 'string');
        names = [prefix, names(get(Hndl.VOWEL, 'value'), 2:3)];
        if startsWith(prefix, 'out_c')
            found = dir(voxoutdir([strrep(names, ' ', '') '*.mat']));
            names = found(1).name;
        end
        name = voxoutdir(strrep(names, ' ', ''));
        if ~endsWith(name, '.mat')
            name = [name '.mat'];
        end
    end

    function checkvowel(label, prefix)
        % area function of the selected vowel; curves and time axis of its
        % result file PREFIX, or a note if there is none (PREFIX empty)
        d = get(Hndl.figureNumber, 'UserData');
        [d.radius, d.spacing] = areadata(get(Hndl.VOWEL, 'value'));
        tubes = [d.spacing*ones(numel(d.radius), 1), d.radius(:), d.radius(:)];
        if get(Hndl.TractCalcMode, 'value') == 2
            tubes = radiusconvert(d.radius, d.spacing, areaintpol(d.radius, ...
                d.properties.maxsegments, d.properties.maxdevlimit));
        end
        p  = contourpatch;
        ok = isscalar(waterfallwindows) && isscalar(p);
        if ok
            xx = reshape(p.XData(2:end-1), [], size(tubes, 1));
            ok = max(abs(xx(1, :)' - 1e4*pi*tubes(:, 2).^2)) < 1e-9 ...
                && max(abs(xx(end, :)' - 1e4*pi*tubes(:, 3).^2)) < 1e-9;
        end
        q    = findobj(Hndl.voctractfigplot, 'Type', 'patch', 'EdgeColor', 'flat');
        note = findobj(Hndl.voctractfigplot, 'Tag', 'noresult');
        if isempty(prefix)
            label = [label ', no result: area function with a note'];
            ok = ok && isempty(q) && isscalar(note) ...
                && isempty(findobj(Hndl.voctractfig, 'Type', 'colorbar'));
        else
            label = [label ', result: area function and curves'];
            S  = load(resultfile(prefix));
            yy = S.data.out.h;
            zz = get(q, 'ZData');
            ok = ok && isscalar(q) && isempty(note) && size(zz, 2) == size(yy, 1) ...
                && max(abs(max(abs(zz), [], 1)' - max(abs(yy), [], 2)/max(abs(yy(:))))) < 1e-12 ...
                && abs(max(xlim(Hndl.voctractfigplot))*S.data.Fs/1000 - size(yy, 2)) < 1 + 1e-6;   % starts at 0 or at the first sample
        end
        check(sprintf('vowel %d, %s', get(Hndl.VOWEL, 'value'), label), ok);
    end

    function p = contourpatch
        p = findobj(findobj(Hndl.voctractfig, 'Tag', 'areafunction'), 'Type', 'patch');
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

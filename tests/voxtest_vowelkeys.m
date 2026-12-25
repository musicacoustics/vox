function voxtest_vowelkeys(voxdir)
%VOXTEST_VOWELKEYS  Arrow keys step through the vowels (#76)
%   voxtest_vowelkeys(voxdir) works in voxdir (a copy of VOX/matlab) and
%   calls the KeyPressFcn of the controls as MATLAB does for a key:
%   1. down and up choose the next and the previous vowel, load its result
%      and its area function and draw it; nothing beyond the first and the
%      last vowel, with other keys, with Ctrl or during a calculation
%   2. keys that arrive while a vowel is being drawn: every key counts, the
%      last vowel is drawn
%   3. which controls take the keys: the vowel popup and all buttons, not
%      the other popups, sliders and edit fields
%   What MATLAB itself does with a key (open the list, move the focus) needs
%   a visible window with the keyboard focus and is not tested here.
%   Run it hidden (see runvoxtests).

global TMAX Hndl %#ok<GVMIS> VOX is driven through its globals
fprintf('MATLAB %s, arrow keys in %s\n', version, voxdir);
cd(voxdir);
nfail = 0;
vox;
set(Hndl.surfs, 'value', 0);
TMAX = 5;
set(Hndl.DurationStr, 'string', '5');
vox('refreshDuration', 'strsli');
nvowel = size(char(get(Hndl.VOWEL, 'String')), 1);
y = cell(1, 4);
for v = 1:3
    set(Hndl.VOWEL, 'value', v);
    vox('refreshPopup');
    vox('tractcalc');
    d = get(Hndl.figureNumber, 'UserData');
    y{v} = d.y;
end

% 1) steps
set(Hndl.VOWEL, 'value', 1);
vox('refreshPopup');
checkvowel('start', 1);
key(Hndl.VOWEL, 'downarrow');     checkvowel('down on the popup', 2);
key(Hndl.keyfocus, 'downarrow');  checkvowel('down', 3);
key(Hndl.TractCalc, 'uparrow');   checkvowel('up on the button Calc', 2);
key(Hndl.keyfocus, 'uparrow');    checkvowel('up', 1);
key(Hndl.keyfocus, 'uparrow');    checkvowel('up at the first vowel', 1);
key(Hndl.keyfocus, 'a');          checkvowel('letter', 1);
key(Hndl.keyfocus, 'downarrow', {'control'});  checkvowel('Ctrl + down', 1);
set(Hndl.VOWEL, 'Enable', 'off');
key(Hndl.keyfocus, 'downarrow');  checkvowel('down during a calculation', 1);
set(Hndl.VOWEL, 'Enable', 'on');
set(Hndl.VOWEL, 'value', nvowel);
vox('refreshPopup');
key(Hndl.keyfocus, 'downarrow');
check(sprintf('down at the last vowel: %d of %d', get(Hndl.VOWEL, 'value'), nvowel), get(Hndl.VOWEL, 'value') == nvowel);

% 2) two more keys while the first one is being drawn
set(Hndl.VOWEL, 'value', 1);
vox('refreshPopup');
drawn = 0;
listen = addlistener(Hndl.VOWEL, 'Value', 'PostSet', @(~, ~) morekeys);
key(Hndl.keyfocus, 'downarrow');
delete(listen);
checkvowel(sprintf('down, and down again while drawing (%d)', drawn), 3);
check('ready for the next key', ~isappdata(Hndl.VOWEL, 'drawing'));

% 3) controls
h = findall(Hndl.figureNumber, 'Type', 'uicontrol');
haskey = ~cellfun(@isempty, get(h, 'KeyPressFcn'));
own    = ismember(get(h, 'Style'), {'popupmenu', 'slider', 'edit', 'listbox', 'text', 'frame'}) & h ~= Hndl.VOWEL;
check(sprintf('keys on %d of %d controls', nnz(haskey), numel(h)), isequal(haskey, ~own));

vox('closevox');
if nfail == 0
    fprintf('RESULT PASS arrow keys: next and previous vowel with its result, limits, fast keys, controls\n');
else
    fprintf('RESULT FAIL %d checks failed\n', nfail);
    exit(1);
end

    function key(h, name, modifier)
        if nargin < 3
            modifier = {};
        end
        f = get(h, 'KeyPressFcn');
        f(h, struct('Key', name, 'Modifier', {modifier}));
    end

    function morekeys
        if drawn == 0
            drawn = 1;
            setappdata(Hndl.VOWEL, 'drawing', true);   % as while the first one is drawn
            key(Hndl.keyfocus, 'downarrow');
            rmappdata(Hndl.VOWEL, 'drawing');
        end
    end

    function checkvowel(label, v)
        d = get(Hndl.figureNumber, 'UserData');
        l = findobj(Hndl.mainaxes1, 'Type', 'line');
        ok = get(Hndl.VOWEL, 'value') == v && isequal(d.y, y{v}) && isequal(d.radius(:), reshape(areadata(v), [], 1)) ...
            && any(arrayfun(@(q) isequal(reshape(get(q, 'YData'), 1, []), y{v}), l));
        check(sprintf('%s: vowel %d, result loaded and drawn (%s)', label, get(Hndl.VOWEL, 'value'), d.filename), ok);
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

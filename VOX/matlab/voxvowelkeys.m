function voxvowelkeys(src, event)
%VOXVOWELKEYS  Step through the vowels with the arrow keys (#76)
%   VOXVOWELKEYS(SRC, EVENT) is the KeyPressFcn of the vowel popup and of the
%   buttons of the main window. Arrow down and up choose the next and the
%   previous vowel and show it at once, as a selection with the mouse does
%   (vox('refreshPopup')).
%
%   The popup menu itself cannot do this: since MATLAB R2025a an arrow key
%   only opens its list, and MATLAB hears nothing of the steps in the open
%   list. So the popup hands the keyboard over to Hndl.keyfocus, a button of
%   one pixel without a function. This also closes the list.
%
%   Other popups, sliders and edit fields keep their arrow keys: click the
%   vowel popup first. Keys that arrive while a vowel is being drawn only
%   count; the last vowel is drawn at the end.
%
%   See also vox, voxgui.

global Hndl %#ok<GVMIS> handles of all VOX windows

step = strcmp(event.Key, 'downarrow') - strcmp(event.Key, 'uparrow');
if step == 0 || ~isempty(event.Modifier) || ~strcmp(get(Hndl.VOWEL, 'Enable'), 'on')
    return   % the popup is disabled during a calculation
end
if isequal(src, Hndl.VOWEL)
    if isMATLABReleaseOlderThan('R2025a')
        return   % this popup changes its value and calls vox itself
    end
    uicontrol(Hndl.keyfocus);
end

nvowel = size(char(get(Hndl.VOWEL, 'String')), 1);
vowel  = min(nvowel, max(1, get(Hndl.VOWEL, 'Value') + step));
if vowel == get(Hndl.VOWEL, 'Value')
    return   % first or last vowel
end
set(Hndl.VOWEL, 'Value', vowel);
if isappdata(Hndl.VOWEL, 'drawing')
    return   % the running call below draws this vowel as well
end
setappdata(Hndl.VOWEL, 'drawing', true);
done = onCleanup(@() finish(Hndl.VOWEL));
drawn = 0;
while ishghandle(Hndl.VOWEL) && get(Hndl.VOWEL, 'Value') ~= drawn
    drawn = get(Hndl.VOWEL, 'Value');
    vox('refreshPopup');
    drawnow;   % further keys arrive here
end
end

function finish(h)
if ishghandle(h)
    rmappdata(h, 'drawing');
end
end

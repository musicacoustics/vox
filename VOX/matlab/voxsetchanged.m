function voxsetchanged(h, varargin)
%VOXSETCHANGED  Set only those properties of a graphics object that change
%   VOXSETCHANGED(H, NAME, VALUE, ...) compares every VALUE with the current
%   one and sets only the different ones, so that drawnow draws only objects
%   that have changed (#77).
%
%   See also plotmass, testfill.

changed = false(size(varargin));
for k = 1:2:numel(varargin)
    if ~isequaln(get(h, varargin{k}), varargin{k+1})
        changed([k k+1]) = true;
    end
end
if any(changed)
    set(h, varargin{changed});
end
end

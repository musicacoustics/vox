function s = voxoutside(value, R)
%VOXOUTSIDE  Is a value beyond the physiological range of voxrange? (#100)
%   S = VOXOUTSIDE(VALUE, R) with R = VOXRANGE(NAME) is -1 below, 0 inside
%   and 1 above the physiological range; the limits themselves are inside.
%
%   See also voxrange.

s = (value > R.physio(2) + 1e-9*abs(R.physio(2))) - (value < R.physio(1) - 1e-9*abs(R.physio(1)));
end

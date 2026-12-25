function V = plotmassview(xv, xm, zv, zm, fextxv, fextxm, dv, dm, thv, thm, a, MAXM, Infold)
%PLOTMASSVIEW  Shapes of the masses in the window "Deflection of masses" [mm]
%   V = PLOTMASSVIEW(...) returns the coordinates for the 2D views that
%   plotmass draws. All masses of a view and type are one patch (one column
%   per mass) and all edge lines of a view are one line (separated by NaN):
%   moving 7 objects is much faster than moving 190 (#77).
%      V.side1, V.side2   side view of one fold: vocalis, mucosa (X, Y)
%      V.top1, V.top2     top view of both folds: vocalis, mucosa (X, Y, C)
%      V.toplines         top view: medial edges of the right fold (X, Y)
%      V.openlines        opening view: medial edges of both folds (X, Y)
%      V.open             opening view: distance of the folds from the
%                         midline, fold 1 below, fold 2 above (X, Y, C);
%                         mucosa red, over the midline blue; vocalis green,
%                         over the midline cyan
%   The 3D view is drawn by testfill.
%
%   See also plotmass, testfill, voxvibrorow.

i    = 1:MAXM;
y    = (i-1)*a;
rvo  = reshape(Infold.rvoffset(i)/10000, 1, []);
lvo  = reshape(Infold.lvoffset(i)/10000, 1, []);
rmo  = reshape(Infold.rmoffset(i)/10000, 1, []);
lmo  = reshape(Infold.lmoffset(i)/10000, 1, []);
wide = a*ones(1, MAXM);

% side view
V.side1 = boxes(y, zv(1,i)-thv/2, wide, thv);
V.side2 = boxes(y, zm(1,i)-thm/2, wide, thm);

% top view; the colour changes if an external force influences the folds
V.top1 = boxes([xv(2,i)-dv/2-rvo, -xv(1,i)-dv/2], [y y], [dv+rvo, dv+lvo], a);
V.top2 = boxes([xm(2,i)-dm/2-rmo, -xm(1,i)-dm/2], [y y], [dm+rmo, dm+lmo], a);
V.top1.C = [0.5 0.5 0.5];
V.top2.C = [0.7 0.7 0.7];
if sum(sum(fextxv)) > 0
    V.top1.C = [0.6 0 0];
elseif sum(sum(fextxv)) < 0
    V.top1.C = [0 0.6 0];
end
if sum(sum(fextxm)) > 0
    V.top2.C = [0.8 0 0];
elseif sum(sum(fextxm)) < 0
    V.top2.C = [0 0.8 0];
end

% edge lines; the one of the vocalis only where it is medial of the mucosa
ev = xv(:,i)-dv/2;
em = xm(:,i)-dm/2;
ev2 = ev(2,:);  ev2(~(xv(2,i) < xm(2,i))) = NaN;
ev1 = ev(1,:);  ev1(~(xv(1,i) < xm(1,i))) = NaN;
V.toplines  = segments([ev2, em(2,:)], [ev2, em(2,:)], [y y], a);
V.openlines = segments([ev2, em(2,:), ev1, -em(1,:)], [ev2+dv, em(2,:), ev1, -em(1,:)], [y y y y], a);

% opening
[x1, w1, c1] = opening(em(1,:), ev(1,:), rmo, rvo, rvo);
[x2, w2, c2] = opening(em(2,:), ev(2,:), rmo, rvo, -rvo);
V.open   = boxes([x1 x2], [y, (i+MAXM-1)*a], [w1 w2], a);
V.open.C = [c1; c2];
end

function [x, w, c] = opening(em, ev, rmo, rvo, rvoneg)
% bar between the midline and the mass that is closer to it
muc = em < ev;
e   = ev;  e(muc) = em(muc);
off = rvo; off(muc) = rmo(muc);
neg = e < 0;
x = zeros(size(e));
w = e - off;                       % open: from the midline to the edge
x(neg & muc)  = e(neg & muc) - rmo(neg & muc);
x(neg & ~muc) = e(neg & ~muc) + rvoneg(neg & ~muc);
w(neg) = abs(x(neg));              % over the midline
w(e == 0) = 0;
c = zeros(numel(e), 3);
c(muc & ~neg, 1)  = 1;             % red
c(~muc & ~neg, 2) = 1;             % green
c(neg, 3)         = 1;             % blue
c(neg & ~muc, 2)  = 1;             % cyan
end

function B = boxes(x, y, w, h)
% rectangles [m] with the corner (x, y), as columns [mm]
B.X = 1000*[x; x+w; x+w; x];
B.Y = 1000*[y; y; y+h; y+h];
end

function L = segments(x1, x2, y, h)
% lines from (x1, y) to (x2, y+h), separated by NaN [mm]
gap = nan(size(x1));
L.X = reshape(1000*[x1; x2; gap], 1, []);
L.Y = reshape(1000*[y; y+h; gap], 1, []);
end

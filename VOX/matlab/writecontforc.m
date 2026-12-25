%writecontforc writes the contact forc of each vocalis folds in seperate matics
%considering vocalis, mucosa, x-direction and z-Direction
%Here are also the matrics timeA and massaxis computed, which are used for
%displaying 3D grafics in displaycontforc.m


% siggi creates the matrices in full length before the loop (#77); the n for
% the rows comes from siggi (n = 1 in combi mode)
fcxv_left(n,1:MAXM)  = fcxv(1,1:MAXM); %fcxv_left is a (nxMAXM) matric with the contforc values for vocalis, left side and x-direction.
fcxm_left(n,1:MAXM)  = fcxm(1,1:MAXM);

fcxv_right(n,1:MAXM) = fcxv(2,1:MAXM);
fcxm_right(n,1:MAXM) = fcxm(2,1:MAXM);

fczv_left(n,1:MAXM)  = fczv(1,1:MAXM);
fczm_left(n,1:MAXM)  = fczm(1,1:MAXM);

fczv_right(n,1:MAXM) = fczv(2,1:MAXM);
fczm_right(n,1:MAXM) = fczm(2,1:MAXM);

timeA(n,1:MAXM)      = n/Fs;
massaxis(n,1:MAXM)   = 1:MAXM;



%writeimpulse, writes the impulse of each vocalis folds in seperate matics
%considering vocalis, mucosa, x-direction and z-Direction
%(displayed in displayimpuls.m over timeA and massaxis of writecontforc.m)


% siggi creates the matrices in full length before the loop (#77); the n for
% the rows comes from siggi (n = 1 in combi mode)
impulse_vx_left(n,1:MAXM)  = impulse_vx(1,1:MAXM); %impulse_vx_left is a (nxMAXM) matric with the impulse values for vocalis, left side and x-direction.
impulse_mx_left(n,1:MAXM)  = impulse_mx(1,1:MAXM);

impulse_vx_right(n,1:MAXM) = impulse_vx(2,1:MAXM);
impulse_mx_right(n,1:MAXM) = impulse_mx(2,1:MAXM);

impulse_vz_left(n,1:MAXM)  = impulse_vz(1,1:MAXM);
impulse_mz_left(n,1:MAXM)  = impulse_mz(1,1:MAXM);

impulse_vz_right(n,1:MAXM) = impulse_vz(2,1:MAXM);
impulse_mz_right(n,1:MAXM) = impulse_mz(2,1:MAXM);

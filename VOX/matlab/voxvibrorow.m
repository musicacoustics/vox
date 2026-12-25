function row = voxvibrorow(xv, xm, dv, dm, Infold, MAXM)
%VOXVIBROROW  One time step of the phonovibrogram
%   ROW = VOXVIBROROW(XV, XM, DV, DM, INFOLD, MAXM) returns the distances of
%   the fold edges from the midline [m]: ROW(1:MAXM) fold 1, ROW(2*MAXM:-1:
%   MAXM+1) fold 2, each at the mass (mucosa or vocalis) that is closer to
%   the midline. Where the folds overlap, both get the mean position.
%   Calculated for every sample; was part of the display in plotmass (#77).
%
%   See also siggi, plotmass.

row = zeros(1, 2*MAXM);
for i = 1:MAXM
    if xm(1,i) -dm/2 < xv(1,i) -dv/2
        row(i) = xm(1,i)-dm/2-(Infold.rmoffset(i)/10000);
    else
        row(i) = xv(1,i)-dv/2-(Infold.rvoffset(i)/10000);
    end
    if xm(2,i) -dm/2 < xv(2,i)-dv/2
        row(2*MAXM-i+1) = xm(2,i)-dm/2-(Infold.rmoffset(i)/10000);
    else
        row(2*MAXM-i+1) = xv(2,i)-dv/2-(Infold.rvoffset(i)/10000);
    end

    if row(i) + row(2*MAXM-i+1) < 0
        DeltaVib = row(i) + row(2*MAXM-i+1);
        row(i) = row(i)- DeltaVib/2;
        row(2*MAXM-i+1) = row(2*MAXM-i+1) - DeltaVib/2;
    end
end
end

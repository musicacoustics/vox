% time discrete calculation of new mass position from differential equations of
% movement
%-------------------------------------------------------------------------
%deq16m.m
%
%
%
% input:
%
%	from inifold.m
%
%		T				:			Timestep
%
%	from cplforc.m
%
%		fxv			:		x-component of the resulting springforce
%									on the vocalis-mass
%		fxm			:		x-component of the resulting springforce
%									on the mucosa-mass
%		fzv			:		x-component of the resulting springforce
%									on the vocalis-mass
%		fzm			:		x-component of the resulting springforce
%									on the mucosa-mass
%
%	from aerforc.m
%
%		fexv			:		x-component of the aerodynamic force
%									on the vocalis-masses
%		fexm			:		x-component of the aerodynamic force
%									on the mucosa-masses
%		fezv			:		z-component of the aerodynamic force
%									on the vocalis-masses
%		fezm			:		z-component of the aerodynamic force
%									on the mucosa-masses
%
%	from contforc.m
%
%		fcxv		:		contactforce on the vocalis-mass
%		fcxm		:		contactforce on the mucosa-mass
%		fczv		:		contactforce on the vocalismass caused by the mucosamass
%		fczm		:		contactforce on the mucosamass caused by the vocalismass
%
%	from dampforc.m
%
%		fdxv		:		x-component of the dampingforce acting
%								on the vocalis-mass
%		fdxm		:		x-component of the dampingforce acting
%								on the mucosa-mass
%		fdzv		:		z-component of the dampingforce acting
%								on the vocalis-mass
%		fdzm		:		z-component of the dampingforce acting
%								on the mucosa-mass
%
%   from external_forces.m
%
%       fextzv      :       z-component of external force on vocalis
%
%       fextzm      :       z-component of external force on mucosa
%
%
% output:
%
%		xv			:		x-component of new vocalisposition
%		xm			:		x-component of new mucosaposition
%		zv			:		z-component of new vocalisposition
%		zm			:		z-component of new mucosaposition
%
%
% used files:
%
%		--
%
%
%----------------------------------------------------------------------

function [xv,xm,zv,zm] = deq16m(T, fxv, fxm, fzv, fzm, ...
   fexv, fexm, fezv, fezm, ...
   fcxv, fcxm, fczv, fczm, ...
   fdxv, fdxm, fdzv, fdzm, ...
   fextzv, fextzm, ...
   x_1, x_2, z_1, z_2, lmv, rmv, lmm, rmm)

global MAXM


xv_1(:,1:MAXM) = x_1(:,1:MAXM);
xm_1(:,1:MAXM) = x_1(:,MAXM+1:2*MAXM);
xv_2(:,1:MAXM) = x_2(:,1:MAXM);
xm_2(:,1:MAXM) = x_2(:,MAXM+1:2*MAXM);
zv_1(:,1:MAXM) = z_1(:,1:MAXM);
zm_1(:,1:MAXM) = z_1(:,MAXM+1:2*MAXM);
zv_2(:,1:MAXM) = z_2(:,1:MAXM);
zm_2(:,1:MAXM) = z_2(:,MAXM+1:2*MAXM);

% both folds and all masses at once, the operations in the same order as in the
% former loops over single masses (bit-identical, #77)
% left fold
J = 1:MAXM;
xv(1,J) = T^2./reshape(lmv(J),1,[]) .* (fxv(1,J) + fdxv(1,J) + fcxv(1,J) + fexv(1,J)  + fextzv(1,J)) + 2*xv_1(1,J) - xv_2(1,J);
xm(1,J) = T^2./reshape(lmm(J),1,[]) .* (fxm(1,J) + fdxm(1,J) + fcxm(1,J) + fexm(1,J)  + fextzm(1,J)) + 2*xm_1(1,J) - xm_2(1,J);
zv(1,J) = T^2./reshape(lmv(J),1,[]) .* (fzv(1,J) + fdzv(1,J) + fczv(1,J) + fezv(1,J)) + 2*zv_1(1,J) - zv_2(1,J);
zm(1,J) = T^2./reshape(lmm(J),1,[]) .* (fzm(1,J) + fdzm(1,J) + fczm(1,J) + fezm(1,J))+ 2*zm_1(1,J) - zm_2(1,J);

% right fold
J = 1:MAXM;
xv(2,J) = T^2./reshape(rmv(J),1,[]) .* (fxv(2,J) + fdxv(2,J) + fcxv(2,J) + fexv(2,J)  + fextzv(2,J)) + 2*xv_1(2,J) - xv_2(2,J);
xm(2,J) = T^2./reshape(rmm(J),1,[]) .* (fxm(2,J) + fdxm(2,J) + fcxm(2,J) + fexm(2,J)  + fextzm(2,J)) + 2*xm_1(2,J) - xm_2(2,J);
zv(2,J) = T^2./reshape(rmv(J),1,[]) .* (fzv(2,J) + fdzv(2,J) + fczv(2,J) + fezv(2,J)) + 2*zv_1(2,J) - zv_2(2,J);
zm(2,J) = T^2./reshape(rmm(J),1,[]) .* (fzm(2,J) + fdzm(2,J) + fczm(2,J) + fezm(2,J)) + 2*zm_1(2,J) - zm_2(2,J);
% 
% for i = 1:2
%    Kasi(i)= 1;
% end



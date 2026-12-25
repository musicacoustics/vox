% Script, called by siggi (Fold Calc with GRON): signals up to sample n for
% the window "Sound pressure during calculation"
time     = (1:n)/Fs*1000;
Vektor1  = [rvocmm(1:n);rtrachmm(1:n);minareamm(1:n)];
Vektor2  = [y(1:n);ysub(1:n);ys0(1:n)];
Vektor6  = [sum_uccm(1:n);gradient(sum_uccm(1:n))];
Vektor31 = [max(testfexv1,[],2)';max(testfexm1,[],2)';max(testfezv1,[],2)';max(testfezm1,[],2)'];
Vektor32 = [max(testfexv2,[],2)';max(testfexm2,[],2)';max(testfezv2,[],2)';max(testfezm2,[],2)'];
Vektor41 = [max(testfyxv1,[],2)';max(testfyxm1,[],2)';max(testfyzv1,[],2)';max(testfyzm1,[],2)'];
Vektor42 = [max(testfyxv2,[],2)';max(testfyxm2,[],2)';max(testfyzv2,[],2)';max(testfyzm2,[],2)'];
Vektor51 = [max(testfdxv1,[],2)';max(testfdxm1,[],2)';max(testfdzv1,[],2)';max(testfdzm1,[],2)'];
Vektor52 = [max(testfdxv2,[],2)';max(testfdxm2,[],2)';max(testfdzv2,[],2)';max(testfdzm2,[],2)'];

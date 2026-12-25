function voxtest_demo(voxdir)
%VOXTEST_DEMO  Self-running show voxdemo (#95)
%   voxtest_demo(voxdir) works in voxdir (a copy of VOX/matlab): the show runs
%   once in German with short pauses and saves its pictures; it ends without
%   an error, returns to the folder and leaves the files of voxdir unchanged.
%   Run it hidden (see runvoxtests).
fprintf('MATLAB %s, show in %s\n', version, voxdir);
cd(voxdir);
here = cd;   % voxdir may be written with / instead of \
before = list(voxdir);
pics = [tempname '_voxdemo'];
voxdemo(Language="de", Speed=20, Pictures=pics);
n  = numel(dir(fullfile(pics, '*.png')));
ok = n >= 4 && strcmp(cd, here) && isequal(before, list(voxdir));
vox('closevox');
fprintf('%d pictures in %s, files unchanged: %d\n', n, pics, isequal(before, list(voxdir)));
if ok
    fprintf('RESULT PASS show: no error, own files unchanged\n');
else
    fprintf('RESULT FAIL show\n');
    exit(1);
end
end

function s = list(folder)
d = dir(fullfile(folder, '**', '*'));
d = d(~[d.isdir]);
s = [{d.name}; {d.bytes}; {d.datenum}];
end

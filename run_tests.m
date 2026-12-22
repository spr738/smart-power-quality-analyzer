root=fileparts(mfilename('fullpath'));
addpath(fullfile(root,'src'));
results=runtests(fullfile(root,'tests'));
disp(table(results));
assertSuccess(results);

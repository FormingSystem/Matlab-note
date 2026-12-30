% Use an isolated MATLAB -batch process with this script's folder as pwd.
% SPDX-License-Identifier: Apache-2.0
assert(isempty(matlab.project.rootProject))
assert(~exist('n','var') && ~exist('y','var'))
assert(isempty(which('desk13_slots')))
baseDir13 = pwd;
root13 = tempname;
mkdir(root13)
src13 = fullfile(root13,'src','measure');
script13 = fullfile(src13,'desk13_slots.m');
p13 = matlab.project.createProject("Name","ScopeDemo","Folder",root13);
mkdir(src13)
fid13 = fopen(script13,'wt');
fprintf(fid13,'n = 4;\ny = 2*n;\n');
fclose(fid13);
log13 = fopen(fullfile(tempdir,'project_scope_test.txt'),'wt');
fprintf(log13,'MATLAB R%s\n',version('-release'));
fprintf(log13,'stage                which  path  n? y?   n   y\n');
addFile(p13,script13);
close(p13)
cd(baseDir13)
p13 = openProject(root13);
assert(isempty(which('desk13_slots')))
assert(~exist('n','var') && ~exist('y','var'))
assert(isfile(script13))
show13(log13,'file.only.open',src13,script13)
addPath(p13,src13);
close(p13)
cd(baseDir13)
show13(log13,'before',src13,script13)
p13 = openProject(root13);
show13(log13,'plain.open',src13,script13)
assert(strcmp(which('desk13_slots'),script13))
assert(~exist('n','var') && ~exist('y','var'))
desk13_slots
show13(log13,'plain.run',src13,script13)
assert(n == 4 && y == 8)
close(p13)
show13(log13,'plain.close',src13,script13)
assert(isempty(which('desk13_slots')))
assert(n == 4 && y == 8)
clear n y
p13 = openProject(root13);
n = 5; y = 10;
close(p13)
show13(log13,'plain.old',src13,script13)
p13 = openProject(root13);
show13(log13,'plain.reopen',src13,script13)
assert(n == 5 && y == 10)
clear n y
addStartupFile(p13,script13);
assert(~exist('n','var') && ~exist('y','var'))
show13(log13,'startup.configured',src13,script13)
close(p13)
clear n y
show13(log13,'startup.before',src13,script13)
p13 = openProject(root13);
show13(log13,'startup.open',src13,script13)
assert(n == 4 && y == 8)
close(p13)
show13(log13,'startup.close',src13,script13)
assert(isempty(which('desk13_slots')) && n == 4 && y == 8)
n = 5; y = 10;
show13(log13,'startup.old',src13,script13)
p13 = openProject(root13);
show13(log13,'startup.reopen',src13,script13)
assert(n == 4 && y == 8)
close(p13)
assert(isempty(which('desk13_slots')) && n == 4 && y == 8)
cd(baseDir13)
fclose(log13);
type(fullfile(tempdir,'project_scope_test.txt'))
disp('DESK13_PROJECT_OK')

function show13(fid,stage,src,file)
    seen = strcmp(which('desk13_slots'),file);
    onpath = any(strcmpi(strsplit(path,pathsep),src));
    assert(seen == onpath)
    nHere = evalin('base','exist(''n'',''var'')');
    yHere = evalin('base','exist(''y'',''var'')');
    nv = NaN;
    yv = NaN;
    if nHere, nv = evalin('base','n'); end
    if yHere, yv = evalin('base','y'); end
    fprintf(fid,'%-20s %5d %5d %3d %2d %3g %3g\n',stage,seen,onpath,nHere,yHere,nv,yv);
end

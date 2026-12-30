% SPDX-License-Identifier: Apache-2.0
% Fresh MATLAB -batch test, independent of check_desktop_refs.
assert(isempty(matlab.project.rootProject) && isempty(which('read_count')))
here13 = pwd;
scratch13 = tempname;
mkdir(scratch13)
sensor13 = fullfile(scratch13,'Sensor');
app13 = fullfile(scratch13,'App');
sdir13 = fullfile(sensor13,'lib');
lib13 = matlab.project.createProject("Name","Sensor","Folder",sensor13);
mkdir(sdir13)
writelines(["function n = read_count()";"    n = 10;";"end"],fullfile(sdir13,'read_count.m'));
addFile(lib13,fullfile(sdir13,'read_count.m'));
addPath(lib13,sdir13);
close(lib13)
cd(here13)
p13 = matlab.project.createProject("Name","App","Folder",app13);
writelines(["function n = read_count()";"    n = 20;";"end"],fullfile(app13,'read_count.m'));
addFile(p13,fullfile(app13,'read_count.m'));
addReference(p13,sensor13,"relative");
close(p13)
cd(here13)
p13 = openProject(app13);
cd(app13)
assert(strcmpi(pwd,app13))
fid13 = fopen(fullfile(tempdir,'project_shadow.txt'),'wt');
fprintf(fid13,'MATLAB R%s\npwd = App\n',version('-release'));
names13(fid13,scratch13)
n13 = read_count();
assert(n13 == 20)
fprintf(fid13,'read_count() = %d\n',n13);
movefile(fullfile(app13,'read_count.m'),fullfile(scratch13,'read_count.m'))
fprintf(fid13,'Moved App/read_count.m outside both projects.\n');
n13 = read_count();
assert(n13 == 10)
fprintf(fid13,'immediate read_count() = %d\n',n13);
names13(fid13,scratch13)
fclose(fid13);
type(fullfile(tempdir,'project_shadow.txt'))
close(p13)
cd(here13)
function names13(fid,base)
    fprintf(fid,'which read_count -all\n');
    files = which('read_count','-all');
    for j = 1:numel(files)
        assert(startsWith(files{j},base))
        fprintf(fid,'  %s\n',strrep(extractAfter(files{j},length(base)+1),'\','/'));
    end
end

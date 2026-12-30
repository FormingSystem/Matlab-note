% SPDX-License-Identifier: Apache-2.0
% Fresh MATLAB -batch, with this folder as pwd. Leave templates off the path.
assert(isempty(matlab.project.rootProject))
assert(isempty(which('desk13_app')) && isempty(which('desk13_sensor')))
assert(~exist('z13','var') && ~exist('appReady13','var') && ~exist('sensorReady13','var'))
here13 = pwd;
templates13 = fullfile(here13,'..','..','Part01','07_functions','examples','projects13','templates');
scratch13 = tempname;
mkdir(scratch13)
log13 = fopen(fullfile(scratch13,'project_refs.txt'),'wt');
assert(log13 ~= -1)
fprintf(log13,'MATLAB R%s\n',version('-release'));
fprintf(log13,'%-21s App Sensor  z13  locals sensorReady13 appReady13\n','stage');
sensor13 = fullfile(scratch13,'Sensor');
app13 = fullfile(scratch13,'App');
sdir13 = fullfile(sensor13,'lib');
adir13 = fullfile(app13,'src');
lib13 = matlab.project.createProject("Name","Sensor","Folder",sensor13);
mkdir(sdir13)
copyfile(fullfile(templates13,'desk13_sensor.m'),sdir13);
addFile(lib13,fullfile(sdir13,'desk13_sensor.m'));

close(lib13)
cd(here13)
p13 = matlab.project.createProject("Name","App","Folder",app13);
mkdir(adir13)
copyfile(fullfile(templates13,'desk13_app.m'),adir13);
addFile(p13,fullfile(adir13,'desk13_app.m'));
addPath(p13,adir13);
state13('app.only')
expectMissing13()
addReference(p13,sensor13,"relative");
state13('ref.without.lib.path')
expectMissing13()
close(p13)
cd(here13)
lib13 = openProject(sensor13);
addPath(lib13,sdir13);
close(lib13)
cd(here13)
state13('closed')
p13 = openProject(app13);
state13('app.open')
assert(~exist('z13','var') && ~exist('sensorReady13','var') && ~exist('appReady13','var'))
z13 = desk13_app(400);
assert(z13 == 0.8)
state13('app.call.400')
close(p13)
cd(here13)
assert(z13 == 0.8 && isempty(which('desk13_app')) && isempty(which('desk13_sensor')))
state13('app.close')
p13 = openProject(app13);
assert(z13 == 0.8)
state13('app.reopen')
z13 = desk13_app(125);
assert(z13 == 0.25)
state13('app.call.125')
close(p13)
cd(here13)
clear z13
lib13 = openProject(sensor13);
copyfile(fullfile(templates13,'desk13_sensor_init.m'),sensor13);
addFile(lib13,fullfile(sensor13,'desk13_sensor_init.m'));
addStartupFile(lib13,fullfile(sensor13,'desk13_sensor_init.m'));
close(lib13)
cd(here13)
assert(~exist('sensorReady13','var'))
p13 = openProject(app13);
assert(sensorReady13 == 1 && ~exist('appReady13','var') && ~exist('z13','var'))
state13('sensor.startup')
copyfile(fullfile(templates13,'desk13_app_init.m'),app13);
addFile(p13,fullfile(app13,'desk13_app_init.m'));
addStartupFile(p13,fullfile(app13,'desk13_app_init.m'));
close(p13)
cd(here13)
assert(~exist('appReady13','var'))
clear sensorReady13
state13('startup.before')
p13 = openProject(app13);
assert(sensorReady13 == 1 && appReady13 == 1 && ~exist('z13','var'))
state13('both.startup')
close(p13)
cd(here13)
assert(sensorReady13 == 1 && appReady13 == 1 && isempty(which('desk13_sensor')))
state13('both.close')
fclose(log13);
type(fullfile(scratch13,'project_refs.txt'))

function expectMissing13()
    try
        evalin('base','z13 = desk13_app(400);')
    catch err
        assert(strcmp(err.identifier,'MATLAB:UndefinedFunction'))
        assert(strcmp(err.stack(1).name,'desk13_app'))
        assert(~evalin('base','exist(''z13'',''var'')'))
        fprintf(evalin('base','log13'),'  desk13_app(400) -> %s in %s, line %d\n', ...
            err.identifier,err.stack(1).name,err.stack(1).line);
        return
    end
    error('Expected the call to desk13_sensor to fail.')
end

function state13(stage)
    a = evalin('base','adir13');
    s = evalin('base','sdir13');
    foundApp = strcmpi(which('desk13_app'),fullfile(a,'desk13_app.m'));
    foundSensor = strcmpi(which('desk13_sensor'),fullfile(s,'desk13_sensor.m'));
    assert(foundApp == any(strcmpi(strsplit(path,pathsep),a)))
    assert(foundSensor == any(strcmpi(strsplit(path,pathsep),s)))
    names = {'raw','mv','volts','code','step','millivolts'};
    locals = sum(ismember(names,evalin('base','who')));
    assert(locals == 0)
    z = '-';
    if evalin('base','exist(''z13'',''var'')'), z = num2str(evalin('base','z13')); end
    sensorSet = evalin('base','exist(''sensorReady13'',''var'')');
    appSet = evalin('base','exist(''appReady13'',''var'')');
    fprintf(evalin('base','log13'),'%-21s %3d %6d %4s %7d %13d %10d\n', ...
        stage,foundApp,foundSensor,z,locals,sensorSet,appSet);
end

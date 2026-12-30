function appRoot = build_pair13()
% 新建独立练习副本。返回 App 的绝对路径，两个工程都保持关闭。
% SPDX-License-Identifier: Apache-2.0
    assert(isempty(matlab.project.rootProject),'请用未打开其他工程的练习会话。')
    original = pwd;
    back = onCleanup(@() cd(original));
    templates = fullfile(fileparts(mfilename('fullpath')),'templates');
    base = tempname;
    mkdir(base)
    sensorRoot = fullfile(base,'Sensor');
    appRoot = fullfile(base,'App');
    createPart(sensorRoot,'Sensor','lib',fullfile(templates,'desk13_sensor.m'),[])
    createPart(appRoot,'App','src',fullfile(templates,'desk13_app.m'),sensorRoot)
end

function createPart(root,name,sub,source,dependency)
    p = matlab.project.createProject("Name",name,"Folder",root);
    finish = onCleanup(@() close(p));
    folder = fullfile(root,sub);
    mkdir(folder)
    [~,stem,ext] = fileparts(source);
    target = fullfile(folder,[stem ext]);
    copyfile(source,target)
    addFile(p,target);
    addPath(p,folder);
    if ~isempty(dependency)
        addReference(p,dependency,"relative");
    end
end

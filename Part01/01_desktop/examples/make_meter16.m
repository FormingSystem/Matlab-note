function lab = make_meter16
% 创建一份供手动打开和导入的 Meter 练习工程。lab = make_meter16;
% SPDX-License-Identifier: Apache-2.0
    assert(isempty(matlab.project.currentProject),'请在没有打开工程的会话中练习。')
    assert(isempty(which('app_main')) && isempty(which('scale_temp')), ...
        '已有同名程序，请换用干净的练习会话。')
    start = pwd;
    restore = onCleanup(@() cd(start)); %#ok<NASGU>
    lab = tempname;
    [ok,msg] = mkdir(lab);
    assert(ok && isempty(msg))
    src = fullfile(lab,'source');
    models = fullfile(src,'models');
    mkdir(models)
    main = fullfile(src,'app_main.m');
    helper = fullfile(models,'scale_temp.m');
    writelines(["function y=app_main(t)";"y=scale_temp(t);";"end"],main)
    writelines(["function y=scale_temp(t)";"y=t*2;";"end"],helper)
    writelines("Local note",fullfile(src,'note.txt'))
    p = matlab.project.createProject('Folder',src,'Name','Meter');
    guard = onCleanup(@() close(p)); %#ok<NASGU>
    addFile(p,main);
    addFolderIncludingChildFiles(p,models);
    addPath(p,models);
    export(p,fullfile(lab,'Meter.mlproj'))
end

function values = meter_archive78
% 普通源码、完整工程副本和项目归档。运行 values = meter_archive78;
% SPDX-License-Identifier: Apache-2.0
    assert(isempty(matlab.project.currentProject),'请先在没有打开工程的会话中练习。')
    start = pwd;
    base = tempname;
    [ok,msg] = mkdir(base);
    assert(ok && isempty(msg))
    guard = onCleanup(@() finish(base,start)); %#ok<NASGU>
    src = fullfile(base,'source');
    models = fullfile(src,'models');
    copy = fullfile(base,'copy');
    dest = fullfile(base,'extract');
    archive = fullfile(base,'Meter.mlproj');
    mkdir(models)
    main = fullfile(src,'app_main.m');
    helper = fullfile(models,'scale_temp.m');
    writelines(["function y=app_main(t)";"y=scale_temp(t);";"end"],main)
    writelines(["function y=scale_temp(t)";"y=t*2;";"end"],helper)
    writelines("Local note",fullfile(src,'note.txt'))

    p = matlab.project.createProject('Folder',src,'Name','Meter');
    files = string({p.Files.Path});
    assert(~any(ismember(files,[string(main) string(models) string(helper)])))
    fprintf('MATLAB R%s\n',version('-release'))
    fprintf('Created  main=%d models=%d helper=%d\n', ...
        any(files==main),any(files==models),any(files==helper))
    addFile(p,main);
    addFolderIncludingChildFiles(p,models);
    files = string({p.Files.Path});
    assert(all(ismember([string(main) string(models) string(helper)],files)))
    fprintf('Registered  main=%d models=%d helper=%d onPath=%d\n', ...
        any(files==main),any(files==models),any(files==helper), ...
        any(strcmpi(strsplit(path,pathsep),models)))
    addPath(p,models);
    close(p)

    p = openProject(src);
    values(1) = measureAndClose(p,src,4);
    copyfile(src,copy)
    p = openProject(copy);
    export(p,archive)
    fprintf('Meter.mlproj exists=%d\n',isfile(archive))
    values(2) = measureAndClose(p,copy,7);
    p = matlab.project.extractProject(archive,dest);
    values(3) = measureAndClose(p,dest,9);
    fprintf('values = [%g %g %g]\n',values)
end

function y = measureAndClose(p,root,t)
    assert(strcmpi(root,p.RootFolder) && strcmpi(root,pwd))
    [~,name] = fileparts(root);
    models = fullfile(root,'models');
    assert(strcmpi(which('app_main'),fullfile(root,'app_main.m')))
    assert(strcmpi(which('scale_temp'),fullfile(models,'scale_temp.m')))
    assert(any(strcmpi(strsplit(path,pathsep),models)))
    note = isfile(fullfile(root,'note.txt'));
    assert(note == ~strcmp(name,'extract'))
    y = app_main(t);
    assert(y==2*t)
    fprintf('%s  both local, note=%d, app_main(%d)=%g\n',name,note,t,y)
    close(p)
    onPath = any(strcmpi(strsplit(path,pathsep),models));
    assert(~onPath && isempty(matlab.project.currentProject))
    fprintf('Closed  models on path=%d\n',onPath)
end

function finish(base,start)
    p = matlab.project.currentProject;
    if ~isempty(p) && startsWith(string(p.RootFolder),string(base)+filesep)
        close(p)
    end
    cd(start)
    rmdir(base,'s')
end

function logText = check_curves901(folder)
% 分段和整份运行都只清理本次创建的图窗。可指定新的结果图目录。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfolder(folder) && ~isfile(folder),'请另选新的输出目录。')
        mkdir(folder)
    end
    restore = domain901_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    src = strrep(fileread(fullfile(here,'curves901.m'),'Encoding','UTF-8'), ...
        sprintf('\r\n'),newline);
    parts = regexp(src,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==8)
    logText = sprintf('第二篇 P09.01　函数图与读数\nMATLAB R%s，curves901.m 分节实测\n',version('-release'));
    outputs = cell(1,7);
    for j = 1:7
        lines = splitlines(strtrim(parts{j+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',j)))
        outputs{j} = replay(strjoin(lines(2:end),newline),j,folder);
        logText = [logText newline lines{1} newline outputs{j} newline]; %#ok<AGROW>
    end
    allOutputs = replay(src,0,'');
    compact = @(s) regexprep(strtrim(s),'\s+',' ');
    assert(strcmp(compact(allOutputs),compact(strjoin(outputs,newline))))
    fprintf('CURVES901_OK sections=7\n')
end

function out = replay(source,n,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    cleanup = onCleanup(@() finish(entry,previous)); %#ok<NASGU>
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    if n==0
        assert(numel(created)==7)
        return
    end
    assert(isscalar(created))
    ax = findobj(created,'Type','axes');
    assert(isscalar(ax) && numel(findall(ax,'Tag','xArrow'))==1 ...
        && numel(findall(ax,'Tag','yArrow'))==1)
    curves = findobj(ax,'Type','functionline');
    paths = findobj(ax,'Type','line');
    switch n
        case 1
            assert(isequal(curves.XRange,[0 2000]) && isequal(xlim(ax),[-170 2380]))
            assert(isequal(paths.XData,[0 1500 2000]) && isequal(paths.YData,[0 3 10/3]))
            assert(curves.Function(4000)==4)
        case 2
            assert(curves.MeshDensity==31 && isequal(curves.XRange,[0 2]))
            chord = paths(arrayfun(@(h) numel(h.XData)==3,paths));
            assert(interp1(chord.XData,chord.YData,0.5)==0.5 && curves.Function(0.5)==0.25)
        case 3
            assert(isempty(curves) && numel(paths)==3)
            gap = paths(arrayfun(@(h) numel(h.XData)==5,paths));
            joined = paths(arrayfun(@(h) numel(h.XData)==4,paths));
            assert(isequaln(gap.YData,[0 1 NaN 3 4]) && interp1(joined.XData,joined.YData,1)==2)
        case 4
            assert(numel(curves)==2)
            moved = curves(arrayfun(@(h) isequal(h.XRange,[3 19]),curves));
            assert(isequal(moved.Function([3 7 19]),[1 3 5]))
        case 5
            assert(isequal(ax.DataAspectRatio,[1 1 1]) && numel(curves)==2)
            square = curves(arrayfun(@(h) isequal(h.XRange,[0 2]),curves));
            root = curves(arrayfun(@(h) isequal(h.XRange,[0 4]),curves));
            assert(square.Function(2)==4 && root.Function(4)==2)
        case 6
            assert(isequal(curves.XRange,[0 4]))
            assert(abs(curves.Function(2*log(2))-2)<1e-12)
            assert(abs(curves.Function(4)-4/exp(2))<1e-12)
        case 7
            assert(isequal(curves.Function(0:0.5:2),[0 1 0 1 0]))
    end
    if ~isempty(folder)
        print(created,fullfile(folder,sprintf('curves901_%02d.png',n)),'-dpng','-r120')
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

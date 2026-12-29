function logText = check_plots902(folder)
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
    src = strrep(fileread(fullfile(here,'plots902.m'),'Encoding','UTF-8'), ...
        sprintf('\r\n'),newline);
    parts = regexp(src,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==5)
    logText = sprintf('第二篇 P09.02　割线、采样点与极限\nMATLAB R%s，plots902.m 分节实测\n',version('-release'));
    outputs = cell(1,4);
    for j = 1:4
        lines = splitlines(strtrim(parts{j+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',j)))
        outputs{j} = replay(strjoin(lines(2:end),newline),j,folder);
        logText = [logText newline lines{1} newline outputs{j} newline]; %#ok<AGROW>
    end
    allOutputs = replay(src,0,'');
    compact = @(s) regexprep(strtrim(s),'\s+',' ');
    assert(strcmp(compact(allOutputs),compact(strjoin(outputs,newline))))
    fprintf('PLOTS902_OK sections=4\n')
end

function out = replay(source,n,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    cleanup = onCleanup(@() finish(entry,previous)); %#ok<NASGU>
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    if n==0
        assert(numel(created)==4)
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
            assert(isequal(curves.XRange,[0 6]) && numel(paths)==3)
            volts = [6 6/exp(1) 6/exp(2)];
            assert(max(abs(curves.Function([0 3 6])-volts)) < 1e-12)
            for line = paths.'
                assert(max(abs(line.YData-curves.Function(line.XData))) < 1e-12)
            end
            assert(any(arrayfun(@(h) isequal(h.XData,[0 3 6]),paths)))
            assert(any(arrayfun(@(h) isequal(h.XData,[0 3]),paths)))
            assert(any(arrayfun(@(h) isequal(h.XData,[0 6]),paths)))
        case 2
            assert(numel(paths)==2)
            for line = paths.'
                assert(isequal(line.XData,[0 1 3 6]) && isequal(line.YData,[6 5 3 0]))
            end
            mid = [0.5 2 4.5];
            for dt = 1:3
                label = findobj(ax,'Type','text','String',sprintf('间隔 %d s',dt));
                assert(isscalar(label) && label.Position(1)==mid(dt))
            end
        case 3
            segment = paths(arrayfun(@(h) numel(h.XData)==2,paths));
            hole = paths(arrayfun(@(h) isequal(h.YData,2),paths));
            point = paths(arrayfun(@(h) isequal(h.YData,4),paths));
            assert(isequal(segment.XData,[-1 3]) && isequal(segment.YData,[0 4]))
            assert(hole.XData==1 && point.XData==1)
            assert(isequal(hole.MarkerFaceColor,[1 1 1]) && ~isequal(point.MarkerFaceColor,[1 1 1]))
        case 4
            mark = paths(arrayfun(@(h) isequal(h.XData,0),paths));
            sides = paths(arrayfun(@(h) numel(h.XData)==3,paths));
            assert(mark.YData==0 && isequal(sides.XData,[-2 0 2]))
            assert(isequal(sides.YData,[2 0 2]))
            assert(isequal(diff(sides.YData)./diff(sides.XData),[-1 1]))
    end
    if ~isempty(folder)
        print(created,fullfile(folder,sprintf('plots902_%02d.png',n)),'-dpng','-r120')
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

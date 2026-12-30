function logText = check_graph308b(folder)
% 逐节和整份运行，复查坐标、曲线、标记、图例和回显。指定新目录时导出各图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph308b.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==3)
    logText = sprintf('第二篇 3.8　指数级增长与衰减　练习 Z14～Z22 绘图\nMATLAB R%s，graph308b.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,2);
    for n = 1:2
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:2,''),strjoin(outputs,newline)))
    fprintf('GRAPH308B_OK sections=2\n')
end

function out = replay(source,sections,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous));
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    assert(numel(created)==numel(sections))
    [~,order] = sort([created.Number]);
    for i = 1:numel(sections)
        fig = created(order(i));
        n = sections(i);
        ax = findall(fig,'Type','axes');
        assert(~isempty(ax))
        for j = 1:numel(ax)
            assert(strcmp(ax(j).XAxisLocation,'origin') && strcmp(ax(j).YAxisLocation,'origin'))
            assert(~isempty(findall(ax(j),'Tag','xArrow')) && ~isempty(findall(ax(j),'Tag','yArrow')))
            data = findobj(ax(j),'Type','line');
            assert(~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(any(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        verifyPanels(fig,ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph308b_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'Z16 first = 71.0 C last = 26.57 C'
        'Z20 at two years = 3249.86 3382.49 3520.53'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(numel(ax)==n && numel(findall(fig,'Type','legend'))==n)
    [~,order] = sort(arrayfun(@(a) a.Position(1),ax));
    ax = ax(order);
    p = flipud(findobj(ax(1),'Type','line'));
    x = p(1).XData;
    if n==1
        assert(isequal(x([1 end]),[-20 55]) && numel(p)==4)
        assert(max(abs(p(1).YData-23-24*2.^(-x/20)))<1e-10)
        assert(isequal(p(2).YData,[23 23]))
        assert(isequal(p(3).XData,[0 20]) && isequal(p(3).YData,[47 35]))
        assert(p(4).XData==-20 && p(4).YData==71)
    else
        q = flipud(findobj(ax(2),'Type','line'));
        assert(isequal(x([1 end]),[0 2]) && isequal(ax(1).XLim,ax(2).XLim))
        assert(numel(p)==3 && numel(q)==3)
        for k = 1:3
            assert(isequal(p(k).XData,x) && isequal(q(k).XData,x))
            assert(max(abs(q(k).YData-3000*expm1((k+1)*0.02*x)))<1e-9)
            assert(max(abs(p(k).YData-3000-q(k).YData))<1e-10)
        end
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

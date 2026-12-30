function logText = check_graph308a(folder)
% 逐节和整份运行，复查坐标、曲线、交点、定参点和回显。指定新目录时导出各图。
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
    source = fileread(fullfile(here,'graph308a.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==3)
    logText = sprintf('第二篇 3.8　指数级增长与衰减　Z05、Z08\nMATLAB R%s，graph308a.m 分节实测\n', ...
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
    fprintf('GRAPH308A_OK sections=2\n')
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
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph308a_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {'at year 40 = 207.36 216.00','intersection = 48.20529 d'};
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(ax,n)
    assert(isscalar(ax))
    p = flipud(findobj(ax,'Type','line'));
    assert(numel(p)==4)
    if n==1
        assert(max(abs(p(1).YData-100*exp(log(1.2)*p(1).XData/10)))<1e-10)
        assert(max(abs(p(2).YData-150*exp(log(1.2)*(p(2).XData-20)/10)))<1e-10)
        assert(isequal(p(3).XData,[0 10 20 30]) && isequal(p(3).YData,[100 120 150 180]))
        assert(p(4).XData==40 && p(4).YData==204 && p(4).YData<p(1).YData(end))
    else
        assert(max(abs(p(1).YData-64*exp(-log(2)*p(1).XData/18)))<1e-10)
        assert(isequal(p(2).YData,[10 10]) && isequal(p(3).YData,[0 10]))
        hit = p(4).XData;
        assert(all(p(3).XData==hit) && p(4).YData==10 && abs(64*2^(-hit/18)-10)<1e-10)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

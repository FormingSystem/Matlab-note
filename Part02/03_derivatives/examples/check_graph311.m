function logText = check_graph311(folder)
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
    source = fileread(fullfile(here,'graph311.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==7)
    logText = sprintf('第二篇 第 3 章　3.11　双曲函数\nMATLAB R%s，graph311.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,6);
    for n = 1:6
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:6,''),strjoin(outputs,newline)))
    fprintf('GRAPH311_OK sections=6\n')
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
        assert(isscalar(ax))
        assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
        assert(strcmp(ax.XLabel.String,'x') && strcmp(ax.YLabel.String,'y'))
        assert(isscalar(findall(ax,'Tag','origin')))
        hx = findall(ax,'Tag','xArrow');
        hy = findall(ax,'Tag','yArrow');
        assert(max(hx.XData)>ax.XLim(2) && max(hy.YData)>ax.YLim(2))
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph311_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'sinh(0): 0.000000'
        'cosh(0): 1.000000'
        'tanh(4): 0.999329'
        'x at t = 0: 1.000000'
        'acosh(1): 0.000000'
        'breaks: 2.000000'
    };
    assert(strcmp(out,expected{n}),out)
end

function verifyPanels(ax,n)
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    counts = [3 3 3 2 6 1];
    assert(numel(p)==counts(n) && ~isempty(ax.Legend))
    switch n
        case {1,2}
            assert(isequal(x,-2:0.005:2))
            assert(isequal(p(1).YData,exp(x)/2))
            assert(isequal(p(2).YData,(-1)^n*exp(-x)/2))
            values = {sinh(x),cosh(x)};
            assert(max(abs(values{n}-p(3).YData))<1e-13)
        case 3
            assert(isequal(x,-4:0.01:4) && all(abs(p(1).YData)<1))
            assert(isequal(p(1).YData,tanh(x)))
            assert(all(p(2).YData==1) && all(p(3).YData==-1))
        case 4
            assert(isequal(x,cosh(-1.5:0.005:1.5)) && isequal(p(2).XData,-x))
            assert(max(abs(x.^2-p(1).YData.^2-1))<1e-13)
            assert(isequal(p(1).YData,p(2).YData) && all(diff(p(1).YData)>0))
        case 5
            f = {@sinh,@cosh,@tanh};
            for j = 1:3
                assert(max(abs(f{j}(p(j).YData)-p(j).XData))<1e-13)
            end
            assert(all(p(2).YData>=0) && p(4).XData==1 && p(4).YData==0)
            assert(all(abs(p(3).XData)<1))
        case 6
            y = p.YData;
            assert(isequal(find(isnan(y)),[301 901]))
            assert(max(abs(x(isnan(y))-[-pi/4 pi/4]))<1e-14)
            keep = isfinite(y);
            assert(max(abs(tanh(y(keep))-sin(2*x(keep))))<1e-14)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

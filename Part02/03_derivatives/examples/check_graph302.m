function logText = check_graph302(folder)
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
    source = fileread(fullfile(here,'graph302.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==6)
    logText = sprintf('第二篇 3.2　函数积与商的求导法则\nMATLAB R%s，graph302.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,5);
    for n = 1:5
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:5,''),strjoin(outputs,newline)))
    fprintf('GRAPH302_OK sections=5\n')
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
            assert(n==1 || ~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(any(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph302_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'areas 8.000 2.000 4.500 1.125'
        'x = -1.5 y = -0.446260 slope = 0'
        'left and right of break: 0.99 1.01'
        'at x = -1, 0, 1: 0.36788 0.50000 0.54366'
        'holes in each curve: 1 1'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}),out)
end

function verifyPanels(ax,n)
    assert(isscalar(ax))
    if n==1
        rects = flipud(findobj(ax,'Type','rectangle'));
        assert(isequal(vertcat(rects.Position),[0 0 2 4;2 0 0.5 4;0 4 2 2.25;2 4 0.5 2.25]))
        return
    end
    p = flipud(findobj(ax,'Type','line'));
    assert(numel(p)==3 && numel(ax.Legend.String)==3)
    x = p(1).XData;
    y = p(1).YData;
    d = p(2).YData;
    assert(isequaln(x,p(2).XData))
    if n==3 || n==5
        i = find(isnan(x));
        assert(isscalar(i) && x(i-1)<1 && x(i+1)>1 && ~any(x==1))
        assert(isequal(isnan(x),isnan(y)) && isequal(isnan(x),isnan(d)))
        x(i)=[]; y(i)=[]; d(i)=[];
    end
    switch n
        case 2
            assert(max(abs(d-y-2*exp(x)))<1e-12 && d(x==-1.5)==0)
            assert(abs(min(y)+2*exp(-1.5))<1e-12 && all(p(3).XData==-1.5))
        case 3
            assert(max(abs(y-x-1-2./(x-1)))<1e-10 && all(p(3).XData==1))
            assert(max(abs(d-1+2./(x-1).^2))<1e-9)
        case 4
            assert(all(y(x<0)<0.5) && all(y(x>0)>0.5) && y(x==0)==0.5)
            assert(all(d==0.5) && p(3).XData==0 && p(3).YData==0.5)
        case 5
            assert(max(abs(y-x-1))<1e-12 && max(abs(d-1))<1e-10)
            assert(isequal(p(3).XData,[1 1]) && isequal(p(3).YData,[2 1]))
            assert(isequal(p(3).MarkerFaceColor,[1 1 1]))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

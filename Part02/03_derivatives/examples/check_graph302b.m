function logText = check_graph302b(folder)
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
    source = fileread(fullfile(here,'graph302b.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==7)
    logText = sprintf('第二篇 3.2　切线、导函数与读图\nMATLAB R%s，graph302b.m 分节实测\n', ...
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
    fprintf('GRAPH302B_OK sections=6\n')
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
            file = fullfile(folder,sprintf('graph302b_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'x = 1 y = 1 T = 1'
        'x = 1 y = 1 T = 1'
        'x = -2.41421 f = 0.43184 x = 0.41421 f = -1.25356'
        'x = 0 f = -1 d = 0 dd = 6'
        'f: 3 vertices g: 4 vertices'
        'F, G on [0, 8]'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(isscalar(ax))
    legendObj = findall(fig,'Type','legend');
    assert(isscalar(legendObj) && numel(legendObj.String)==2+(n==4))
    p = flipud(findobj(ax,'Type','line'));
    assert(numel(p)==3-(n==5))
    x = p(1).XData;
    y = p(1).YData;
    if n<=4
        assert(isequal(x,p(2).XData) && all(diff(x)>0))
        d = p(2).YData;
    end
    if n<=2
        assert(p(3).XData==1 && p(3).YData==1)
        assert(y(x==1)==1 && d(x==1)==1)
    end
    switch n
        case 1
            assert(max(abs(y.*(1+x.^2)-2))<1e-12)
            assert(max(abs(d-(1-(x-1))))<1e-12)
        case 2
            assert(max(abs(y.*(x.^2+4)-5*x))<1e-12)
            assert(max(abs(d-(1+0.6*(x-1))))<1e-12)
        case 3
            assert(max(abs(y-(x-1).*(x+1).*exp(x)))<1e-12)
            assert(max(abs(d-y-2*x.*exp(x)))<1e-12)
            assert(max(abs((p(3).XData+1).^2-2))<1e-12)
            assert(isequal(p(3).YData,[0 0]) && diff(p(3).XData)>0)
        case 4
            assert(isequal(x,p(3).XData))
            w = x.^2+1;
            assert(max(abs(y-2+3./w))<1e-12)
            assert(max(abs(w.*d+2*x.*y-4*x))<1e-12)
            assert(max(abs(w.*p(3).YData+4*x.*d+2*y-4))<1e-12)
        case 5
            assert(isequal(x,[-2 0 6]) && isequal(y,[4 3 6]))
            assert(isequal(p(2).XData,[-2 2 3 6]) && isequal(p(2).YData,[1 5 2 5]))
            assert(isequal(legendObj.String,{'f','g'}))
        case 6
            assert(max(abs(y(1:end-1)-(x(1:end-1)-1).^2-2))<1e-12)
            assert(isequal(x(end-1:end),[2 8]) && isequal(y(end-1:end),[3 6]))
            assert(isequal(p(2).XData,[0 3 8]) && isequal(p(2).YData,[1 4 -1]))
            assert(isequal(p(3).XData,[0 1 2 8]) && isequal(p(3).YData,[3 2 3 6]))
            assert(isequal(legendObj.String,{'F','G'}))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end

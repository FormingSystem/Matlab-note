function logText = check_graph303a(folder)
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
    source = fileread(fullfile(here,'graph303a.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==5)
    logText = sprintf('第二篇 3.3　切线与三角函数的导数\nMATLAB R%s，graph303a.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,4);
    for n = 1:4
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:4,''),strjoin(outputs,newline)))
    fprintf('GRAPH303A_OK sections=4\n')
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
            file = fullfile(folder,sprintf('graph303a_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'x = 1.570796 y = 1.570796 T = 1.570796'
        'x = 0.523599 y = 2.255650 T = 2.255650'
        'x = 0.427079 f = 1.770290'
        'x = 0 f = 0 d = 1 dd = 2'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(isscalar(ax))
    leg = findall(fig,'Type','legend');
    assert(isscalar(leg))
    p = flipud(findobj(ax,'Type','line'));
    assert(numel(p)==3 && isequal(p(1).XData,p(2).XData))
    x = p(1).XData;
    y = p(1).YData;
    d = p(2).YData;
    assert(all(diff(x)>0))
    if n<=2
        assert(isequal(leg.String,{'原曲线','切线'}))
        a = p(3).XData;
        assert(isscalar(a) && nnz(x==a)==1 && abs(y(x==a)-d(x==a))<1e-13)
        assert(abs(y(x==a)-p(3).YData)<1e-13)
    end
    switch n
        case 1
            assert(a==pi/2 && all(abs(y-x.*sin(x))<1e-13))
            assert(abs(sin(a)+a*cos(a)-1)<1e-13 && isequal(d,x))
            assert(y(x==0)==0 && d(x==0)==0)
        case 2
            assert(a==pi/6 && all(abs(y-x-2*cos(x))<1e-13))
            assert(abs(1-2*sin(a))<1e-13 && all(d==a+sqrt(3)))
            assert(y(end-100)<d(end-100) && y(end)>d(end))
        case 3
            assert(isequal(leg.String,{'f','f′'}))
            assert(all(abs(x)<pi/2) && all(abs((y+x).*cos(x)-2)<1e-13))
            assert(all(abs((d+1).*cos(x).^2-2*sin(x))<1e-13))
            a = p(3).XData;
            assert(p(3).YData==0 && abs(2*sin(a)-cos(a)^2)<1e-13)
            assert(all(d(x<a)<0) && all(d(x>a)>0))
        case 4
            assert(isequal(leg.String,{'f','f′','f″'}) && isequal(x,p(3).XData))
            assert(all(abs(d-y-exp(x).*cos(x))<1e-13))
            assert(all(abs(p(3).YData-2*(d-y))<1e-13))
            assert(all(abs(y./exp(x)-sin(x))<1e-13))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
